import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';
import '../services/github_service.dart';

class AuthService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _storage = const FlutterSecureStorage();
  
  final Rx<User?> _firebaseUser = Rx<User?>(null);
  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  
  bool get isAuthenticated => _firebaseUser.value != null;

  @override
  void onInit() {
    super.onInit();
    _firebaseUser.bindStream(_auth.authStateChanges());
    ever(_firebaseUser, _handleAuthChange);
  }

  void _handleAuthChange(User? user) async {
    if (user == null) {
      // Navigate to Login
      // Get.offAllNamed('/login');
    } else {
      // Load user profile from Firestore
      // currentUser.value = await _loadUserProfile(user.uid);
      // Navigate to Home
      // Get.offAllNamed('/home');
    }
  }

  Future<void> signInWithGitHub() async {
    try {
      // In a real app, you'd use a package like flutter_github_auth or manual OAuth flow
      // For this example, we assume we get a token from a webview/OAuth flow
      String? githubToken = "MOCK_TOKEN"; // This would come from the OAuth flow
      
      AuthCredential credential = GithubAuthProvider.credential(githubToken);
      UserCredential userCredential = await _auth.signInWithCredential(credential);
      
      if (userCredential.additionalUserInfo?.isNewUser ?? false) {
        // Initial setup for new user: fetch data from GitHub
        await Get.find<GitHubService>().syncGitHubProfile(userCredential.user!.uid, githubToken);
      }
      
      await _storage.write(key: 'github_token', value: githubToken);
    } catch (e) {
      print('GitHub Sign-In Error: $e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await _storage.delete(key: 'github_token');
  }
}
