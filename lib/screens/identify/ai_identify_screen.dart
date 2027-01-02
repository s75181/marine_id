import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../config/constants.dart';
import '../../providers/identification_provider.dart';
import 'ai_result_screen.dart';

class AiIdentifyScreen extends StatefulWidget {
  const AiIdentifyScreen({super.key});

  @override
  State<AiIdentifyScreen> createState() => _AiIdentifyScreenState();
}

class _AiIdentifyScreenState extends State<AiIdentifyScreen> {
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<IdentificationProvider>().loadModel();
    });
  }

  Future<void> _pick(ImageSource source) async {
    final id = context.read<IdentificationProvider>();
    if (!id.modelReady) {
      await id.loadModel();
    }
    final x = await _picker.pickImage(source: source, imageQuality: 85);
    if (x == null) return;
    final file = File(x.path);
    final ok = await id.identify(file);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const AiResultScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(id.error ?? 'Identification failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = context.watch<IdentificationProvider>();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.navyLight,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.navyAccent.withOpacity(0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    id.modelReady
                        ? Icons.check_circle
                        : id.isLoading
                        ? Icons.hourglass_top
                        : Icons.warning_amber,
                    color: id.modelReady
                        ? AppTheme.success
                        : id.isLoading
                        ? AppTheme.silver
                        : AppTheme.warning,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      id.modelReady
                          ? 'On-device model ready (${id.labels.length} classes)'
                          : id.isLoading
                          ? 'Loading model…'
                          : 'Model did not open.',
                      style: GoogleFonts.dmSans(color: AppTheme.silver, fontSize: 14),
                    ),
                  ),
                ],
              ),
              if (id.error != null && !id.isLoading) ...[
                const SizedBox(height: 8),
                Text(id.error!,
                    style: const TextStyle(color: AppTheme.warning, fontSize: 12)),
              ],
              if (!id.modelReady && !id.isLoading) ...[
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => id.loadModel(),
                  child: const Text('Reload'),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 28),
        if (id.isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          )
        else ...[
          ElevatedButton.icon(
            onPressed: () => _pick(ImageSource.camera),
            icon: const Icon(Icons.camera_alt),
            label: Text(
              'Take photo',
              style: GoogleFonts.fraunces(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _pick(ImageSource.gallery),
            icon: const Icon(Icons.photo_library_outlined),
            label: Text(
              'Choose from gallery',
              style: GoogleFonts.fraunces(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ],
        const SizedBox(height: 24),
        Text(
          'Confidence below ${(AppConstants.lowConfidenceThreshold * 100).toInt()}% should be treated as uncertain.',
          style: GoogleFonts.dmSans(
            color: AppTheme.textDim(context),
            fontSize: 14,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}