import 'package:get/get.dart';
import '../../services/post_service.dart';
import '../../models/post_model.dart';

class HomeController extends GetxController {
  final PostService _postService = Get.find<PostService>();
  
  final RxList<PostModel> posts = <PostModel>[].obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    posts.bindStream(_postService.getFeed());
    ever(posts, (_) => isLoading.value = false);
  }

  Future<void> likePost(String postId) async {
    // Optimistic UI could be added here
    await _postService.likePost(postId, 'CURRENT_USER_ID');
  }
}
