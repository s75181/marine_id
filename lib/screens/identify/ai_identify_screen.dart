import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../config/constants.dart';
import '../../providers/identification_provider.dart';
import '../../providers/species_provider.dart';
import '../sightings/add_sighting_screen.dart';
import 'ai_result_screen.dart';

class AiIdentifyScreen extends StatefulWidget {
  const AiIdentifyScreen({super.key});

  @override
  State<AiIdentifyScreen> createState() => _AiIdentifyScreenState();
}

class _AiIdentifyScreenState extends State<AiIdentifyScreen> {
  final _picker = ImagePicker();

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
                    id.modelReady ? Icons.check_circle : Icons.warning_amber,
                    color: id.modelReady ? AppTheme.success : AppTheme.warning,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      id.modelReady
                          ? 'On-device model ready (${id.labels.length} classes)'
                          : 'Model not loaded',
                      style: const TextStyle(color: AppTheme.silver),
                    ),
                  ),
                ],
              ),
              if (id.error != null) ...[
                const SizedBox(height: 8),
                Text(id.error!,
                    style: const TextStyle(color: AppTheme.warning, fontSize: 12)),
              ],
              const SizedBox(height: 8),
              const Text(
                'AI suggestions are not scientifically verified. Always confirm before saving a sighting.',
                style: TextStyle(color: AppTheme.silverDim, fontSize: 12),
              ),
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
            label: const Text('Take photo'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _pick(ImageSource.gallery),
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Choose from gallery'),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => id.loadModel(),
            child: const Text('Reload model'),
          ),
        ],
        const SizedBox(height: 24),
        Text(
          'Confidence below ${(AppConstants.lowConfidenceThreshold * 100).toInt()}% should be treated as uncertain.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

