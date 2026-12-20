import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../models/match_request_model.dart';
import '../models/chat_message_model.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  /// Same chat id for both people, no matter who sent the request.
  static String chatIdFor(String a, String b) {
    final ids = [a, b]..sort();
    return ids.join('_');
  }

  Future<UserCredential> signIn(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential> signUp(String email, String password) async {
    return await _auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> saveUserProfile(UserModel user) async {
    await _db.collection('users').doc(user.uid).set(user.toMap());
  }

  Future<UserModel?> getUserProfile(String uid) async {
    var doc = await _db.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!);
    }
    return null;
  }

  Stream<List<UserModel>> getAllUsers() {
    return _db.collection('users').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList());
  }

  Future<void> sendMatchRequest({
    required String receiverId,
    required String senderName,
    required String receiverName,
    String message = '',
  }) async {
    final id = _db.collection('requests').doc().id;
    final request = MatchRequestModel(
      id: id,
      senderId: _auth.currentUser!.uid,
      senderName: senderName,
      receiverId: receiverId,
      receiverName: receiverName,
      message: message,
      status: 'pending',
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _db.collection('requests').doc(id).set(request.toMap());
  }

  /// Every request I sent or received (newest first).
  Stream<List<MatchRequestModel>> getMyRequests(String uid) {
    return _db
        .collection('requests')
        .where('participants', arrayContains: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map((d) => MatchRequestModel.fromMap(d.data())).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Stream<List<MatchRequestModel>> getIncomingRequests() {
    return _db
        .collection('requests')
        .where('receiverId', isEqualTo: _auth.currentUser?.uid ?? '')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snap) => snap.docs.map((d) => MatchRequestModel.fromMap(d.data())).toList());
  }

  Future<void> updateRequestStatus(String requestId, String status) async {
    await _db.collection('requests').doc(requestId).update({'status': status});
  }

  Stream<List<ChatMessageModel>> getMessages(String chatId) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => ChatMessageModel.fromMap(d.data())).toList());
  }

  Future<void> sendMessage(String chatId, String text) async {
    final id = _db.collection('chats').doc(chatId).collection('messages').doc().id;
    final msg = ChatMessageModel(
      id: id,
      senderId: _auth.currentUser!.uid,
      text: text,
      timestamp: DateTime.now(),
    );
    await _db.collection('chats').doc(chatId).collection('messages').doc(id).set(msg.toMap());
  }
}
