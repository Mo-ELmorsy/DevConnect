import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService extends GetxService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void onInit() {
    super.onInit();
    _initFCM();
  }

  Future<void> _initFCM() async {
    NotificationSettings settings = await _fcm.requestPermission();
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      String? token = await _fcm.getToken();
      if (token != null) {
        _saveTokenToFirestore(token);
      }
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Got a message whilst in the foreground!');
      // Show in-app notification
    });
  }

  Future<void> _saveTokenToFirestore(String token) async {
    // String uid = Get.find<AuthService>().currentUser.value?.uid ?? '';
    // if (uid.isNotEmpty) {
    //   await _firestore.collection('users').doc(uid).update({
    //     'fcmToken': token,
    //   });
    // }
  }

  Stream<QuerySnapshot> getNotifications(String uid) {
    return _firestore
        .collection('notifications')
        .doc(uid)
        .collection('items')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }
}
