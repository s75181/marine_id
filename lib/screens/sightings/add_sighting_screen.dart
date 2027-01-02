import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/sighting_provider.dart';
import '../../providers/species_provider.dart';
import '../../services/location_service.dart';

class AddSightingScreen extends StatefulWidget {
  final Map<String, dynamic>? preselectedSpecies;
  final bool fromAi;
  final double? aiConfidence;
  final String? aiSuggestedLabel;
  final File? initialPhoto;

  const AddSightingScreen({
    super.key,
    this.preselectedSpecies,
    this.fromAi = false,
    this.aiConfidence,
    this.aiSuggestedLabel,
    this.initialPhoto,
  });

  @override
  State<AddSightingScreen> createState() => _AddSightingScreenState();
}

class _AddSightingScreenState extends State<AddSightingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notes = TextEditingController();
  final _picker = ImagePicker();
  final _locationService = LocationService();

  Map<String, dynamic>? _species;
  File? _photo;
  DateTime _date = DateTime.now();
  double? _lat;
  double? _lng;
  String? _locationName;
  bool _saving = false;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    _species = widget.preselectedSpecies;
    _photo = widget.initialPhoto;
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final x = await _picker.pickImage(source: source, imageQuality: 85);
    if (x != null) setState(() => _photo = File(x.path));
  }

  Future<void> _getLocation() async {
    setState(() => _locating = true);
    final pos = await _locationService.getCurrentPosition();
    if (pos != null) {
      _lat = pos.latitude;
      _lng = pos.longitude;
      _locationName = await _locationService.reverseGeocode(_lat!, _lng!);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permission denied or unavailable')),
        );
      }
    }
    if (mounted) setState(() => _locating = false);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_species == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a species')),
      );
      return;
    }
    final user = context.read<AuthProvider>().firebaseUser;
    if (user == null) return;

    setState(() => _saving = true);
    final id = await context.read<SightingProvider>().addSighting(
      userId: user.uid,
      speciesId: _species!['id'] ?? '',
      speciesCommonName: _species!['commonName'] ?? '',
      speciesScientificName: _species!['scientificName'] ?? '',
      photoFile: _photo,
      latitude: _lat,
      longitude: _lng,
      locationName: _locationName,
      sightingDate: _date,
      notes: _notes.text.trim(),
      fromAi: widget.fromAi,
      aiConfidence: widget.aiConfidence,
      aiSuggestedLabel: widget.aiSuggestedLabel,
    );
    setState(() => _saving = false);
    if (!mounted) return;
    if (id != null) {
      final overlay = Overlay.of(context, rootOverlay: true);
      final bottom = MediaQuery.of(context).padding.bottom + 78;
      Navigator.pop(context, true);
      late OverlayEntry entry;
      entry = OverlayEntry(
        builder: (_) => Positioned(
          left: 16,
          right: 16,
          bottom: bottom,
          child: Material(
            color: const Color(0xFF38BDF8),
            elevation: 6,
            borderRadius: BorderRadius.circular(12),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Text(
                'Sighting saved',
                style: TextStyle(
                  color: Color(0xFF0B1F44),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      );
      overlay.insert(entry);
      Future<void>.delayed(const Duration(seconds: 2), () {
        entry.remove();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.read<SightingProvider>().error ?? 'Failed to save',
          ),
        ),
      );
    }
  }

  Future<void> _selectSpecies() async {
    final list = context.read<SpeciesProvider>().allSpecies;
    final selected = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      backgroundColor: AppTheme.navyLight,
      isScrollControlled: true,
      builder: (ctx) {
        return SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.7,
          child: ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, i) {
              final s = list[i];
              return ListTile(
                title: Text(s['commonName'] ?? '',
                    style: const TextStyle(color: AppTheme.white)),
                subtitle: Text(s['scientificName'] ?? '',
                    style: const TextStyle(
                        color: AppTheme.silverDim, fontStyle: FontStyle.italic)),
                onTap: () => Navigator.pop(ctx, s),
              );
            },
          ),
        );
      },
    );
    if (selected != null) setState(() => _species = selected);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.black,
      appBar: AppBar(
        title: const Text('Add Sighting'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Species', style: TextStyle(color: AppTheme.silverDim)),
              subtitle: Text(
                _species == null
                    ? 'Tap to select'
                    : '${_species!['commonName']}\n${_species!['scientificName']}',
                style: const TextStyle(color: AppTheme.white),
              ),
              trailing: const Icon(Icons.chevron_right, color: AppTheme.silver),
              onTap: _selectSpecies,
            ),
            const Divider(),
            const SizedBox(height: 8),
            if (_photo != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(_photo!, height: 160, fit: BoxFit.cover),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Camera'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo),
                    label: const Text('Gallery'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Date', style: TextStyle(color: AppTheme.silverDim)),
              subtitle: Text(DateFormat.yMMMd().add_jm().format(_date),
                  style: const TextStyle(color: AppTheme.white)),
              trailing: const Icon(Icons.calendar_today, color: AppTheme.silver),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (d == null) return;
                final t = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.fromDateTime(_date),
                );
                setState(() {
                  _date = DateTime(
                    d.year,
                    d.month,
                    d.day,
                    t?.hour ?? _date.hour,
                    t?.minute ?? _date.minute,
                  );
                });
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Location', style: TextStyle(color: AppTheme.silverDim)),
              subtitle: Text(
                _locationName ??
                    (_lat != null
                        ? '${_lat!.toStringAsFixed(5)}, ${_lng!.toStringAsFixed(5)}'
                        : 'Not set'),
                style: const TextStyle(color: AppTheme.white),
              ),
              trailing: _locating
                  ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : IconButton(
                icon: const Icon(Icons.my_location, color: AppTheme.silver),
                onPressed: _getLocation,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              maxLines: 3,
              style: const TextStyle(color: AppTheme.silver),
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                alignLabelWithHint: true,
              ),
            ),
            if (widget.fromAi) ...[
              const SizedBox(height: 12),
              Text(
                'Logged from AI suggestion'
                    '${widget.aiConfidence != null ? ' (${(widget.aiConfidence! * 100).toStringAsFixed(1)}%)' : ''}',
                style: const TextStyle(color: AppTheme.aiBadge, fontSize: 12),
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Text('Save sighting'),
            ),
          ],
        ),
      ),
    );
  }
}