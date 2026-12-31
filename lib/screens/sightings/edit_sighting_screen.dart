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

class EditSightingScreen extends StatefulWidget {
  final String sightingId;

  const EditSightingScreen({super.key, required this.sightingId});

  @override
  State<EditSightingScreen> createState() => _EditSightingScreenState();
}

class _EditSightingScreenState extends State<EditSightingScreen> {
  final _notes = TextEditingController();
  final _picker = ImagePicker();
  final _locationService = LocationService();

  Map<String, dynamic>? _species;
  File? _newPhoto;
  String? _existingPhotoUrl;
  DateTime _date = DateTime.now();
  double? _lat;
  double? _lng;
  String? _locationName;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final s = context.read<SightingProvider>().getById(widget.sightingId);
    if (s != null) {
      _notes.text = s.notes;
      _date = s.sightingDate;
      _lat = s.latitude;
      _lng = s.longitude;
      _locationName = s.locationName;
      _existingPhotoUrl = s.photoUrl;
      _species = {
        'id': s.speciesId,
        'commonName': s.speciesCommonName,
        'scientificName': s.speciesScientificName,
      };
    }
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final user = context.read<AuthProvider>().firebaseUser;
    if (user == null || _species == null) return;
    setState(() => _saving = true);
    final ok = await context.read<SightingProvider>().updateSighting(
      sightingId: widget.sightingId,
      userId: user.uid,
      speciesId: _species!['id'],
      speciesCommonName: _species!['commonName'],
      speciesScientificName: _species!['scientificName'],
      newPhotoFile: _newPhoto,
      existingPhotoUrl: _existingPhotoUrl,
      latitude: _lat,
      longitude: _lng,
      locationName: _locationName,
      sightingDate: _date,
      notes: _notes.text.trim(),
    );
    setState(() => _saving = false);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                context.read<SightingProvider>().error ?? 'Update failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.black,
      appBar: AppBar(title: const Text('Edit Sighting')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(_species?['commonName'] ?? 'Species',
                style: const TextStyle(color: AppTheme.white)),
            subtitle: Text(_species?['scientificName'] ?? '',
                style: const TextStyle(color: AppTheme.silverDim)),
            trailing: const Icon(Icons.edit, color: AppTheme.silver),
            onTap: () async {
              final list = context.read<SpeciesProvider>().allSpecies;
              final selected = await showModalBottomSheet<Map<String, dynamic>>(
                context: context,
                backgroundColor: AppTheme.navyLight,
                builder: (ctx) => ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (_, i) => ListTile(
                    title: Text(list[i]['commonName'] ?? '',
                        style: const TextStyle(color: AppTheme.white)),
                    onTap: () => Navigator.pop(ctx, list[i]),
                  ),
                ),
              );
              if (selected != null) setState(() => _species = selected);
            },
          ),
          if (_newPhoto != null)
            Image.file(_newPhoto!, height: 160, fit: BoxFit.cover)
          else if (_existingPhotoUrl != null)
            Image.network(_existingPhotoUrl!, height: 160, fit: BoxFit.cover),
          Row(
            children: [
              TextButton(
                onPressed: () async {
                  final x = await _picker.pickImage(source: ImageSource.gallery);
                  if (x != null) setState(() => _newPhoto = File(x.path));
                },
                child: const Text('Change photo'),
              ),
              TextButton(
                onPressed: () async {
                  final pos = await _locationService.getCurrentPosition();
                  if (pos != null) {
                    setState(() {
                      _lat = pos.latitude;
                      _lng = pos.longitude;
                    });
                    _locationName = await _locationService.reverseGeocode(
                        _lat!, _lng!);
                    setState(() {});
                  }
                },
                child: const Text('Update GPS'),
              ),
            ],
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(DateFormat.yMMMd().add_jm().format(_date),
                style: const TextStyle(color: AppTheme.white)),
            trailing: const Icon(Icons.calendar_today, color: AppTheme.silver),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
              );
              if (d != null) {
                setState(() {
                  _date = DateTime(d.year, d.month, d.day, _date.hour, _date.minute);
                });
              }
            },
          ),
          TextFormField(
            controller: _notes,
            maxLines: 3,
            style: const TextStyle(color: AppTheme.silver),
            decoration: const InputDecoration(labelText: 'Notes'),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Text('Save changes'),
          ),
        ],
      ),
    );
  }
}

