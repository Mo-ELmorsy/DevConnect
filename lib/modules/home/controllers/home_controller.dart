import 'package:get/get.dart';
import '../../../data/models/post_model.dart';
import '../../../data/repositories/post_repository.dart';

class HomeController extends GetxController {
  final PostRepository _postRepo = Get.find<PostRepository>();
  
  final RxList<PostModel> posts = <PostModel>[].obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    posts.bindStream(_postRepo.getPostsStream());
    
    // Manage loading state based on stream updates
    ever(posts, (_) {
      if (isLoading.value) isLoading.value = false;
    });
    
    // Fallback if empty initially
    Future.delayed(const Duration(seconds: 2), () {
      if (isLoading.value) isLoading.value = false;
    });
  }
}
