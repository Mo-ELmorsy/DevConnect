import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../app/routes/app_pages.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/user_repository.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  final Rx<User?> currentUser = Rx<User?>(null);
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    currentUser.bindStream(_auth.authStateChanges());
    ever(currentUser, _setInitialScreen);
  }

  void _setInitialScreen(User? user) {
    if (user == null) {
      Get.offAllNamed(Routes.login);
    } else {
      Get.offAllNamed(Routes.mainLayout);
    }
  }

  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      _showErrorSnackbar('Login Failed', e.message ?? 'An error occurred');
    } catch (e) {
      _showErrorSnackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register(String name, String email, String password) async {
    try {
      isLoading.value = true;
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email, 
        password: password
      );
      await userCredential.user?.updateDisplayName(name);

      final userRepo = Get.find<UserRepository>();
      final userModel = UserModel(
        uid: userCredential.user!.uid,
        displayName: name,
        email: email,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await userRepo.createUserProfile(userModel);

      // Optional: Refresh user so current user has the name immediately, though often not strictly necessary here
      await userCredential.user?.reload();
    } on FirebaseAuthException catch (e) {
      _showErrorSnackbar('Registration Failed', e.message ?? 'An error occurred');
    } catch (e) {
      _showErrorSnackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      isLoading.value = true;
      await _auth.signOut();
    } catch (e) {
      _showErrorSnackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void _showErrorSnackbar(String title, String message) {
    Get.snackbar(
      title, 
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.redAccent.withAlpha(230), // ~0.9 opacity
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
    );
  }
}
