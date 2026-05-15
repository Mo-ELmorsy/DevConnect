import 'package:get/get.dart';
import '../../modules/auth/controllers/auth_controller.dart';
import '../../modules/home/controllers/home_controller.dart';
import '../../modules/create_post/controllers/create_post_controller.dart';
import '../../modules/profile/controllers/profile_controller.dart';
import '../../modules/main_layout/controllers/main_layout_controller.dart';
import '../../modules/chat/controllers/chat_controller.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/repositories/post_repository.dart';
import '../../data/repositories/github_repository.dart';
import '../../data/repositories/chat_repository.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<UserRepository>(UserRepository(), permanent: true);
    Get.put<PostRepository>(PostRepository(), permanent: true);
    Get.put<GitHubRepository>(GitHubRepository(), permanent: true);
    Get.put<ChatRepository>(ChatRepository(), permanent: true);
    Get.put<AuthController>(AuthController(), permanent: true);
    Get.lazyPut<MainLayoutController>(() => MainLayoutController(), fenix: true);
    Get.lazyPut<HomeController>(() => HomeController(), fenix: true);
    Get.lazyPut<CreatePostController>(() => CreatePostController(), fenix: true);
    Get.lazyPut<ProfileController>(() => ProfileController(), fenix: true);
    Get.lazyPut<ChatController>(() => ChatController(), fenix: true);
  }
}
