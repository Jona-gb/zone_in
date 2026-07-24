import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'movie_controller.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  
  var user = Rxn<User>();
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Bind the user stream to reactively track auth state
    user.bindStream(_auth.authStateChanges());
  }

  bool get isLoggedIn => user.value != null;

  Future<void> signUp(String name, String email, String password) async {
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      Get.snackbar("Error", "Please fill in all fields",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
          colorText: Colors.white);
      return;
    }
    try {
      isLoading(true);
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), 
        password: password.trim()
      );
      
      final newUser = credential.user;
      if (newUser != null) {
        // 1. Update display name in Firebase Auth
        await newUser.updateDisplayName(name.trim());
        
        // 2. Bundle all data (name, guest library) and push to Firestore in ONE step
        await Get.find<MovieController>().initializeNewUser(newUser.uid, name.trim());
      }

      Get.back(); // Close signup screen
      Get.snackbar("Success", "Account created successfully",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.greenAccent.withValues(alpha: 0.1),
          colorText: Colors.white);
    } on FirebaseAuthException catch (e) {
      String message = "Sign up failed";
      if (e.code == 'weak-password') {
        message = "The password provided is too weak.";
      } else if (e.code == 'email-already-in-use') {
        message = "An account already exists for that email.";
      } else if (e.code == 'invalid-email') {
        message = "The email address is badly formatted.";
      }
      Get.snackbar("Error", message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
          colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Error", e.toString(),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
          colorText: Colors.white);
    } finally {
      isLoading(false);
    }
  }

  Future<void> signIn(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      Get.snackbar("Error", "Please fill in all fields",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
          colorText: Colors.white);
      return;
    }
    try {
      isLoading(true);
      await _auth.signInWithEmailAndPassword(email: email.trim(), password: password.trim());
      Get.back(); // Go back to profile
    } on FirebaseAuthException catch (e) {
      String message = "Sign in failed";
      if (e.code == 'user-not-found') {
        message = "No user found for that email.";
      } else if (e.code == 'wrong-password') {
        message = "Wrong password provided.";
      } else if (e.code == 'invalid-credential') {
        message = "Invalid email or password.";
      }
      Get.snackbar("Error", message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
          colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Error", e.toString(),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
          colorText: Colors.white);
    } finally {
      isLoading(false);
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      isLoading(true);
      debugPrint("Starting Google Sign-In...");
      
      // Add a timeout to prevent infinite loading
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          debugPrint("Google Sign-In timed out at system level.");
          throw 'Timeout: Google services are not responding. Please check your internet or SHA-1 configuration.';
        },
      );
      
      if (googleUser == null) {
        debugPrint("User cancelled Google Sign-In.");
        isLoading(false);
        return;
      }

      debugPrint("Google Account obtained: ${googleUser.email}. Authenticating with Firebase...");
      
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential userCredential = await _auth.signInWithCredential(credential);
      
      final user = userCredential.user;
      if (user != null) {
        debugPrint("Firebase Auth Success: ${user.uid}");
        if (userCredential.additionalUserInfo?.isNewUser == true) {
          await Get.find<MovieController>().initializeNewUser(user.uid, user.displayName ?? "User");
        }
      }

      if (Get.currentRoute == '/LoginView') {
        Get.back();
      }
    } catch (e) {
      debugPrint("Google Sign-In error details: $e");
      Get.snackbar("Error", "Google Sign-In failed. This often happens if SHA-1 is missing in Firebase Console.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
          duration: const Duration(seconds: 5),
          colorText: Colors.white);
    } finally {
      isLoading(false);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
  }
}
