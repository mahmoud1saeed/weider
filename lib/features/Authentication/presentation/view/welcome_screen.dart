import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:weider/core/services/firebase_authentication_service.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            Image.asset('assets/images/weider.png'),
            Text("Weider"),
            Text("Control in your clients smoothly"),

            ElevatedButton(
              onPressed: () async {
                try {
                  await FirebaseAuthenticationService.signInWithGoogle();
                } catch (e) {
                  log(e.runtimeType.toString());
                }

                // in main function , check auth state
              },
              child: Text("Access you clients"),
            ),
          ],
        ),
      ),
    );
  }
}
