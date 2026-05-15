import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  static Future<void>? _googleSignInInitialization;

  Future<void> _initializeGoogleSignIn() {
    return _googleSignInInitialization ??= _googleSignIn.initialize();
  }

  Future<UserCredential> signUpWithEmail({
    required String fullName,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      final UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final User? user = userCredential.user;

      if (user == null) {
        throw FirebaseAuthException(
          code: 'user-null',
          message: 'User account creation failed.',
        );
      }

      await user.updateDisplayName(fullName.trim());

      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'fullName': fullName.trim(),
        'email': email.trim(),
        'roles': [role],
        'activeRole': role,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'authProvider': 'email',
      });

      return userCredential;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        final UserCredential userCredential =
            await _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password.trim(),
        );

        final User? user = userCredential.user;

        if (user == null) {
          throw FirebaseAuthException(
            code: 'user-null',
            message: 'Login failed.',
          );
        }

        await addRoleToUser(user.uid, role);
        await setActiveRole(user.uid, role);

        return userCredential;
      }

      rethrow;
    }
  }

  Future<UserCredential> loginWithEmail({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  Future<UserCredential> signInWithGoogle({
    String defaultRole = 'renter',
    bool addRoleIfExisting = false,
  }) async {
    UserCredential userCredential;

    if (kIsWeb) {
      final GoogleAuthProvider googleProvider = GoogleAuthProvider();
      userCredential = await _auth.signInWithPopup(googleProvider);
    } else {
      await _initializeGoogleSignIn();

      late final GoogleSignInAccount googleUser;

      try {
        googleUser = await _googleSignIn.authenticate();
      } on GoogleSignInException catch (error) {
        if (error.code == GoogleSignInExceptionCode.canceled) {
          throw FirebaseAuthException(
            code: 'google-cancelled',
            message: 'Google sign-in cancelled.',
          );
        }

        throw FirebaseAuthException(
          code: 'google-sign-in-failed',
          message: error.description ?? 'Google sign-in failed.',
        );
      }

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      userCredential = await _auth.signInWithCredential(credential);
    }

    final User? user = userCredential.user;

    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-null',
        message: 'Google sign-in failed.',
      );
    }

    final DocumentReference userDoc =
        _firestore.collection('users').doc(user.uid);

    final DocumentSnapshot doc = await userDoc.get();

    if (!doc.exists) {
      await userDoc.set({
        'uid': user.uid,
        'fullName': user.displayName ?? '',
        'email': user.email ?? '',
        'roles': [defaultRole],
        'activeRole': defaultRole,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'authProvider': 'google',
      });
    } else {
      await _migrateOldRoleField(user.uid);

      if (addRoleIfExisting) {
        await addRoleToUser(user.uid, defaultRole);
        await setActiveRole(user.uid, defaultRole);
      }
    }

    return userCredential;
  }

  Future<void> addRoleToUser(String uid, String role) async {
    final DocumentReference userDoc = _firestore.collection('users').doc(uid);
    final DocumentSnapshot doc = await userDoc.get();

    if (!doc.exists) {
      return;
    }

    final data = doc.data() as Map<String, dynamic>;

    List<String> roles = [];

    if (data['roles'] is List) {
      roles = List<String>.from(data['roles']);
    } else if (data['role'] is String) {
      roles = [data['role']];
    }

    if (!roles.contains(role)) {
      roles.add(role);
    }

    await userDoc.update({
      'roles': roles,
      'activeRole': role,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setActiveRole(String uid, String role) async {
    final List<String> roles = await getUserRoles(uid);

    if (!roles.contains(role)) {
      throw FirebaseAuthException(
        code: 'role-not-found',
        message: 'This user does not have $role access.',
      );
    }

    await _firestore.collection('users').doc(uid).update({
      'activeRole': role,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<String>> getUserRoles(String uid) async {
    final DocumentSnapshot doc =
        await _firestore.collection('users').doc(uid).get();

    if (!doc.exists) {
      return [];
    }

    final data = doc.data() as Map<String, dynamic>;

    if (data['roles'] is List) {
      return List<String>.from(data['roles']);
    }

    if (data['role'] is String) {
      return [data['role']];
    }

    return [];
  }

  Future<String?> getActiveRole(String uid) async {
    final DocumentSnapshot doc =
        await _firestore.collection('users').doc(uid).get();

    if (!doc.exists) {
      return null;
    }

    final data = doc.data() as Map<String, dynamic>;

    if (data['activeRole'] is String) {
      return data['activeRole'];
    }

    if (data['role'] is String) {
      return data['role'];
    }

    final List<String> roles = await getUserRoles(uid);

    if (roles.isNotEmpty) {
      return roles.first;
    }

    return null;
  }

  Future<String?> getUserRole(String uid) async {
    return await getActiveRole(uid);
  }

  Future<void> _migrateOldRoleField(String uid) async {
    final DocumentReference userDoc = _firestore.collection('users').doc(uid);
    final DocumentSnapshot doc = await userDoc.get();

    if (!doc.exists) {
      return;
    }

    final data = doc.data() as Map<String, dynamic>;

    if (data['roles'] == null && data['role'] is String) {
      await userDoc.update({
        'roles': [data['role']],
        'activeRole': data['role'],
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> logout() async {
    await _auth.signOut();

    if (!kIsWeb) {
      await _initializeGoogleSignIn();
      await _googleSignIn.signOut();
    }
  }
}