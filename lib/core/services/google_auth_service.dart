import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  static Future<void> initialize() async {
    await _googleSignIn.initialize(
      serverClientId: const String.fromEnvironment(
        '146270386030-35cvrs2gqiuanin40mlig7ua42d0meop.apps.googleusercontent.com',
      ),
    );
  }
}

final googleAuthServiceProvider = Provider((ref) => GoogleAuthService());
