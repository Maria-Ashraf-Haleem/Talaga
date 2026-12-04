import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/services/notification_service.dart';

class AuthRepository {
  static final AuthRepository instance = AuthRepository._internal();
  AuthRepository._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // The single admin email for the vending fridge
  static const String adminEmail = 'admin@talaga.com';

  String? currentUserId;
  String? currentUserName;
  String? currentUserEmail;
  String currentUserRole = 'customer'; // 'admin' or 'customer'

  User? get currentUser => _auth.currentUser;
  bool get isAdmin => currentUserRole == 'admin';

  /// 1. Register a new user (Admin if matches adminEmail, otherwise Customer)
  Future<void> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final credential = await _auth.createUserWithEmailAndPassword(
      email: cleanEmail,
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw Exception('Failed to create user account.');
    }

    await user.updateDisplayName(name.trim());

    final role = (cleanEmail == adminEmail) ? 'admin' : 'customer';

    final userData = {
      'uid': user.uid,
      'name': name.trim(),
      'email': cleanEmail,
      'role': role,
      'createdAt': FieldValue.serverTimestamp(),
    };

    await _firestore.collection('users').doc(user.uid).set(userData);

    currentUserId = user.uid;
    currentUserName = name.trim();
    currentUserEmail = cleanEmail;
    currentUserRole = role;

    if (isAdmin) {
      NotificationService.instance.listenToSalesForAdmin();
    } else {
      NotificationService.instance.stopListening();
    }
  }

  /// 2. Sign in an existing user & load their role
  Future<void> loginUser({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );

    if (credential.user == null) {
      throw Exception('Invalid login credentials.');
    }

    await loadCurrentUserSession();
  }

  /// 3. Load user profile & role from Firestore
  Future<void> loadCurrentUserSession() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final doc = await _firestore.collection('users').doc(user.uid).get();
    final email = (user.email ?? '').toLowerCase();

    if (doc.exists && doc.data() != null) {
      final data = doc.data()!;
      currentUserId = user.uid;
      currentUserName = data['name'] ?? user.displayName ?? 'User';
      currentUserEmail = data['email'] ?? email;
      currentUserRole = data['role'] ??
          ((email == adminEmail) ? 'admin' : 'customer');
    } else {
      currentUserId = user.uid;
      currentUserName = user.displayName ?? 'User';
      currentUserEmail = email;
      currentUserRole = (email == adminEmail) ? 'admin' : 'customer';

      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'name': currentUserName,
        'email': currentUserEmail,
        'role': currentUserRole,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    if (isAdmin) {
      NotificationService.instance.listenToSalesForAdmin();
    } else {
      NotificationService.instance.stopListening();
    }
  }

  /// 4. Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// 5. Sign out
  Future<void> signOut() async {
    NotificationService.instance.stopListening();
    await _auth.signOut();
    currentUserId = null;
    currentUserName = null;
    currentUserEmail = null;
    currentUserRole = 'customer';
  }

  static String getReadableErrorMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
        case 'invalid-credential':
          return 'Incorrect email or password. Please check your credentials.';
        case 'wrong-password':
          return 'Incorrect password. Please try again.';
        case 'email-already-in-use':
          return 'This email is already registered. Please sign in instead.';
        case 'weak-password':
          return 'Password is too weak. Use at least 6 characters.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        default:
          return error.message ?? 'Authentication failed. Please try again.';
      }
    }
    return error.toString();
  }
}