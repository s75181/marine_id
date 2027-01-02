import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../config/constants.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _firebaseUser;
  UserModel? _userModel;
  bool _isLoading = false;
  String? _error;

  User? get firebaseUser => _firebaseUser;
  UserModel? get user => _userModel;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _firebaseUser != null;
  String? get error => _error;

  AuthProvider() {
    _auth.authStateChanges().listen((user) async {
      _firebaseUser = user;
      if (user != null) {
        await _loadUserDoc(user.uid);
      } else {
        _userModel = null;
      }
      notifyListeners();
    });
  }

  Future<void> _loadUserDoc(String uid) async {
    try {
      final doc =
      await _firestore.collection(AppConstants.usersCollection).doc(uid).get();
      if (doc.exists) {
        _userModel = UserModel.fromMap(uid, doc.data()!);
      }
    } catch (e) {
      debugPrint('Load user error: $e');
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _auth.signInWithEmailAndPassword(
          email: email.trim(), password: password);
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? 'Login failed';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password);
      final uid = cred.user!.uid;
      await _firestore.collection(AppConstants.usersCollection).doc(uid).set({
        'name': name.trim(),
        'email': email.trim(),
        'photoUrl': null,
        'sightingCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await cred.user!.updateDisplayName(name.trim());
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? 'Registration failed';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    _userModel = null;
    _firebaseUser = null;
    notifyListeners();
  }

  Future<bool> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> refreshUser() async {
    if (_firebaseUser != null) {
      await _loadUserDoc(_firebaseUser!.uid);
      notifyListeners();
    }
  }

  Future<void> updateProfileName(String name) async {
    if (_firebaseUser == null) return;
    await _firebaseUser!.updateDisplayName(name.trim());
    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(_firebaseUser!.uid)
        .update({'name': name.trim()});
    await refreshUser();
  }

  Future<void> updateProfilePhoto(File file) async {
    if (_firebaseUser == null) return;
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}/profile_photos');
    if (!await folder.exists()) await folder.create(recursive: true);
    final dest = File('${folder.path}/${_firebaseUser!.uid}.jpg');
    if (await dest.exists()) await dest.delete();
    await file.copy(dest.path);
    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(_firebaseUser!.uid)
        .set({'localPhotoPath': dest.path}, SetOptions(merge: true));
    await refreshUser();
  }
}
