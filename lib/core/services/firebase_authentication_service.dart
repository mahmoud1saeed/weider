import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weider/core/constants/keys.dart';
import 'package:weider/core/exceptions.dart';

class FirebaseAuthenticationService {
  static Stream<User?> checkAuthState() {
    return FirebaseAuth.instance.authStateChanges();
  }

  static User? checkCurrentUser = FirebaseAuth.instance.currentUser;
  



  static Future<void> init() async {
    await GoogleSignIn.instance.initialize(
      clientId: dotenv.env['CLIENTID'],
      // serverClientId: dotenv.env['SERVERCLIENTID'],
    );
  }

  static Future<void> signInWithGoogle() async {
    try {
      final GoogleSignInAccount googleUser = await GoogleSignIn.instance
          .authenticate();

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final user = await FirebaseAuth.instance.signInWithCredential(credential);
///TODO move it later
      (await SharedPreferences.getInstance()).setString(
        Keys.user,
        user.user!.uid,
      );
    } on Exception catch (e) {
      throw e.toAppException();
    }
  }
}
