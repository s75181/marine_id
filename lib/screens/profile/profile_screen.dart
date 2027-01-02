import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/sighting_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    _nameCtrl.text = auth.user?.name ?? auth.firebaseUser?.displayName ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    final shot = await _picker.pickImage(
      source: source,
      imageQuality: 70,
      maxWidth: 800,
    );
    if (shot == null || !mounted) return;
    await context.read<AuthProvider>().updateProfilePhoto(File(shot.path));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile photo saved on this phone')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final sightings = context.watch<SightingProvider>();
    final path = auth.user?.localPhotoPath;
    final hasPhoto = path != null && File(path).existsSync();

    return Scaffold(
      backgroundColor: AppTheme.bg(context),
      appBar: AppBar(
        title: const Text('Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: AppTheme.navyLight,
                  backgroundImage: hasPhoto ? FileImage(File(path)) : null,
                  child: hasPhoto
                      ? null
                      : Icon(Icons.person, size: 48, color: AppTheme.accent(context)),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Material(
                    color: AppTheme.accent(context),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _pickPhoto,
                      child: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(Icons.camera_alt, size: 18, color: Color(0xFF0B1F44)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _pickPhoto,
            child: const Text('Change photo'),
          ),
          Text(
            auth.user?.name ?? auth.firebaseUser?.displayName ?? 'User',
            textAlign: TextAlign.center,
            style: GoogleFonts.fraunces(
              color: AppTheme.text(context),
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            auth.firebaseUser?.email ?? '',
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(color: AppTheme.textDim(context), fontSize: 14),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.card(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.border(context)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text('${sightings.sightings.length}',
                        style: GoogleFonts.fraunces(
                            color: AppTheme.text(context),
                            fontSize: 22,
                            fontWeight: FontWeight.w600)),
                    Text('Sightings',
                        style: GoogleFonts.dmSans(color: AppTheme.textDim(context), fontSize: 12)),
                  ],
                ),
                Column(
                  children: [
                    Text('${auth.user?.sightingCount ?? sightings.sightings.length}',
                        style: GoogleFonts.fraunces(
                            color: AppTheme.text(context),
                            fontSize: 22,
                            fontWeight: FontWeight.w600)),
                    Text('Recorded',
                        style: GoogleFonts.dmSans(color: AppTheme.textDim(context), fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _nameCtrl,
            style: GoogleFonts.dmSans(color: AppTheme.text(context), fontSize: 16),
            decoration: const InputDecoration(labelText: 'Display name'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () async {
              await context.read<AuthProvider>().updateProfileName(_nameCtrl.text);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Profile updated')),
              );
            },
            child: const Text('Update profile'),
          ),
        ],
      ),
    );
  }
}