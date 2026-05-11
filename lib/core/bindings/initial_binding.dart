import 'package:get/get.dart';
import '../../services/auth_service.dart';
import '../../services/github_service.dart';
import '../../services/post_service.dart';
import '../../services/chat_service.dart';
import '../../services/notification_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AuthService(), permanent: true);
    Get.put(GitHubService(), permanent: true);
    Get.lazyPut(() => PostService(), fenix: true);
    Get.lazyPut(() => ChatService(), fenix: true);
    Get.lazyPut(() => NotificationService(), fenix: true);
  }
}
