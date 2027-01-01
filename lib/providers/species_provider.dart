import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../config/constants.dart';

/// Manages the species catalogue, search and filters (Firestore-backed with local fallback).
class SpeciesProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String? _selectedCategory;
  String? _selectedStatus;
  List<Map<String, dynamic>> _allSpecies = [];
  List<Map<String, dynamic>> _filteredSpecies = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  String? get selectedStatus => _selectedStatus;
  List<Map<String, dynamic>> get species => _filteredSpecies;
  List<Map<String, dynamic>> get allSpecies => _allSpecies;

  List<String> get categories {
    final set =
    _allSpecies.map((s) => s['category'] as String? ?? 'Other').toSet().toList();
    set.sort();
    return set;
  }

  List<String> get statuses {
    final set = _allSpecies
        .map((s) => s['conservationStatus'] as String? ?? '')
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList();
    set.sort();
    return set;
  }

  Future<void> loadSpecies() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final snap = await _firestore
          .collection(AppConstants.speciesCollection)
          .orderBy('commonName')
          .get();

      _allSpecies = snap.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();

      // Fallback: if Firestore is empty, load from local JSON asset
      if (_allSpecies.isEmpty) {
        debugPrint('Firestore species empty – loading from local asset');
        final raw = await rootBundle.loadString('assets/data/species_seed.json');
        final list = json.decode(raw) as List<dynamic>;
        _allSpecies = list.asMap().entries.map((e) {
          final m = Map<String, dynamic>.from(e.value as Map);
          m['id'] = m['modelLabel'] ?? 'local_${e.key}';
          return m;
        }).toList();
      }

      _applyFilters();
    } catch (e) {
      _error = 'Failed to load species: $e';
      debugPrint(_error);
      // Last resort fallback
      try {
        final raw = await rootBundle.loadString('assets/data/species_seed.json');
        final list = json.decode(raw) as List<dynamic>;
        _allSpecies = list.asMap().entries.map((e) {
          final m = Map<String, dynamic>.from(e.value as Map);
          m['id'] = m['modelLabel'] ?? 'local_${e.key}';
          return m;
        }).toList();
        _applyFilters();
        _error = null;
      } catch (_) {}
    }

    _isLoading = false;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void setCategory(String? category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void setStatus(String? status) {
    _selectedStatus = status;
    _applyFilters();
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _selectedStatus = null;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredSpecies = _allSpecies.where((s) {
      final common = (s['commonName'] as String? ?? '').toLowerCase();
      final scientific = (s['scientificName'] as String? ?? '').toLowerCase();
      final q = _searchQuery.toLowerCase();

      final matchesSearch =
          q.isEmpty || common.contains(q) || scientific.contains(q);

      final matchesCategory =
          _selectedCategory == null || s['category'] == _selectedCategory;

      final matchesStatus = _selectedStatus == null ||
          s['conservationStatus'] == _selectedStatus;

      return matchesSearch && matchesCategory && matchesStatus;
    }).toList();
  }

  Map<String, dynamic>? getById(String id) {
    try {
      return _allSpecies.firstWhere((s) => s['id'] == id);
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic>? getByModelLabel(String label) {
    try {
      return _allSpecies.firstWhere((s) => s['modelLabel'] == label);
    } catch (_) {
      return null;
    }
  }

  List<Map<String, dynamic>> get aiSupportedSpecies =>
      _allSpecies.where((s) => s['aiSupported'] == true).toList();
}