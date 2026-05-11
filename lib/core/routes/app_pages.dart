import 'package:get/get.dart';
import '../modules/home/home_view.dart';
import '../modules/home/home_controller.dart';
import '../modules/home/create_post_view.dart';
import '../modules/home/create_post_controller.dart';
import '../modules/profile/profile_view.dart';
import '../modules/profile/profile_controller.dart';

class AppPages {
  static final routes = [
    GetPage(
      name: '/',
      page: () => const HomeView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => HomeController());
      }),
    ),
    GetPage(
      name: '/create-post',
      page: () => const CreatePostView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => CreatePostController());
      }),
    ),
    GetPage(
      name: '/profile',
      page: () => const ProfileView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => ProfileController());
      }),
    ),
  ];
}
