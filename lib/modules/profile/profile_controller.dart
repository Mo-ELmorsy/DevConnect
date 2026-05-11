import 'package:get/get.dart';
import '../../services/auth_service.dart';
import '../../services/github_service.dart';
import '../../models/user_model.dart';

class ProfileController extends GetxController {
  final GitHubService _githubService = Get.find<GitHubService>();
  final AuthService _authService = Get.find<AuthService>();

  final Rx<UserModel?> user = Rx<UserModel?>(null);
  final RxList<Map<String, dynamic>> repos = <Map<String, dynamic>>[].obs;
  final RxMap<String, dynamic> languageStats = <String, dynamic>{}.obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    user.value = _authService.currentUser.value;
    if (user.value != null) {
      _loadGitHubData();
    }
  }

  Future<void> _loadGitHubData() async {
    isLoading.value = true;
    try {
      final username = user.value!.githubUsername;
      repos.value = await _githubService.getRepositories(username);
      languageStats.value = await _githubService.getLanguageStats(username);
    } catch (e) {
      print('Error loading profile data: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
