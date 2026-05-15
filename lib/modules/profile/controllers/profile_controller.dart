import 'package:get/get.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/user_repository.dart';
import '../../auth/controllers/auth_controller.dart';

class ProfileController extends GetxController {
  final UserRepository _userRepo = Get.find<UserRepository>();
  final AuthController _authController = Get.find<AuthController>();

  final Rx<UserModel?> userProfile = Rx<UserModel?>(null);
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = _authController.currentUser.value;
    if (user != null) {
      try {
        isLoading.value = true;
        final profile = await _userRepo.getUserProfile(user.uid);
        userProfile.value = profile;
      } catch (e) {
        Get.snackbar('Error', 'Failed to load profile');
      } finally {
        isLoading.value = false;
      }
    } else {
      isLoading.value = false;
    }
  }

  void logout() {
    _authController.logout();
  }
}
