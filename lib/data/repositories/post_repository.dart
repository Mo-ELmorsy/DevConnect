import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/post_model.dart';

class PostRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'posts';

  Future<void> createPost(PostModel post) async {
    final docRef = _firestore.collection(_collection).doc();
    final newPost = post.copyWith(id: docRef.id);
    await docRef.set(newPost.toMap());
  }

  Stream<List<PostModel>> getPostsStream() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return PostModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Stream<List<PostModel>> getUserPostsStream(String uid) {
    return _firestore
        .collection(_collection)
        .where('authorId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return PostModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }
}
