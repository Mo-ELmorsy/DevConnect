import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../models/post_model.dart';

class PostService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createPost(PostModel post) async {
    await _firestore.collection('posts').add(post.toFirestore());
  }

  Stream<List<PostModel>> getFeed() {
    return _firestore
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => PostModel.fromFirestore(doc)).toList());
  }

  Future<void> likePost(String postId, String userId) async {
    final postRef = _firestore.collection('posts').doc(postId);
    final likeRef = postRef.collection('likes').doc(userId);

    return _firestore.runTransaction((transaction) async {
      DocumentSnapshot likeDoc = await transaction.get(likeRef);
      if (!likeDoc.exists) {
        transaction.set(likeRef, {'createdAt': FieldValue.serverTimestamp()});
        transaction.update(postRef, {'likesCount': FieldValue.increment(1)});
      } else {
        transaction.delete(likeRef);
        transaction.update(postRef, {'likesCount': FieldValue.increment(-1)});
      }
    });
  }
}
