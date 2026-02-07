import 'package:cloud_firestore/cloud_firestore.dart';

class ChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<String> startChat({
    required String currentUid,
    required String otherUid,
    required String itemId,
    required String itemTitle,
    required String itemType,
    String itemImageUrl = "",
  }) async {
    // 1) search existing chat for same item and same pair
    final q = await _db
        .collection("chats")
        .where("itemId", isEqualTo: itemId)
        .where("users", arrayContains: currentUid)
        .get();

    for (final doc in q.docs) {
      final data = doc.data();
      final users = List<String>.from(data["users"] ?? []);
      if (users.contains(otherUid)) return doc.id;
    }

    // 2) create chat
    final ref = _db.collection("chats").doc();

    await ref.set({
      "users": [currentUid, otherUid],
      "itemId": itemId,
      "itemTitle": itemTitle,
      "itemType": itemType,
      "itemImageUrl": itemImageUrl,
      "lastMessage": "",
      "lastMessageAt": FieldValue.serverTimestamp(),
      "createdAt": FieldValue.serverTimestamp(),
    });

    return ref.id;
  }

  // ✅ chat list (icons)
  Stream<QuerySnapshot<Map<String, dynamic>>> chatsStream(String uid) {
    return _db
        .collection('chats')
        .where('users', arrayContains: uid)
        .orderBy('lastMessageAt', descending: true)
        .snapshots();
  }

  // ✅ messages
  Stream<QuerySnapshot<Map<String, dynamic>>> messagesStream(String chatId) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // ✅ send message (save to firebase)
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String text,
  }) async {
    final chatRef = _db.collection('chats').doc(chatId);
    final msgRef = chatRef.collection('messages').doc();

    await msgRef.set({
      'id': msgRef.id,
      'senderId': senderId,
      'text': text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    await chatRef.update({
      'lastMessage': text.trim(),
      'lastMessageAt': FieldValue.serverTimestamp(),
    });
  }
}
