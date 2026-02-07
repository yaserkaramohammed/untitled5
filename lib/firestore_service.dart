import 'package:cloud_firestore/cloud_firestore.dart';
import 'item_model.dart';
import 'app_user.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // =========================
  // USERS
  // =========================

  Future<void> createUser(AppUser user) async {
    await _db.collection("users").doc(user.uid).set(user.toMap());
  }

  Future<AppUser?> getUser(String uid) async {
    final doc = await _db.collection("users").doc(uid).get();
    if (!doc.exists) return null;

    final data = doc.data();
    if (data == null) return null;

    return AppUser.fromMap(data);
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _db.collection("users").doc(uid).update(data);
  }

  // =========================
  // ITEMS
  // =========================

  /// ✅ Add item with correct id saved inside document
  Future<String> addItem(ItemModel item) async {
    try {
      final docRef = _db.collection("items").doc();
      final fixedItem = item.copyWith(
        id: docRef.id,
        createdAt: item.createdAt, // keep your timestamp
      );

      await docRef.set(fixedItem.toMap());
      return docRef.id;
    } catch (e) {
      // ignore: avoid_print
      print("❌ Firestore addItem error: $e");
      rethrow;
    }
  }

  /// ✅ Get single item by id
  Future<ItemModel?> getItem(String itemId) async {
    try {
      final doc = await _db.collection("items").doc(itemId).get();
      if (!doc.exists) return null;
      return ItemModel.fromDoc(doc);
    } catch (e) {
      // ignore: avoid_print
      print("❌ Firestore getItem error: $e");
      return null;
    }
  }

  /// ✅ Stream items by type (lost/found)
  Stream<List<ItemModel>> itemsStream(String type) {
    return _db
        .collection("items")
        .where("type", isEqualTo: type)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map((d) => ItemModel.fromDoc(d)).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  /// ✅ Stream items posted by a user
  Stream<List<ItemModel>> myItemsStream(String uid) {
    return _db
        .collection("items")
        .where("ownerId", isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map((d) => ItemModel.fromDoc(d)).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> updateItem(String itemId, Map<String, dynamic> data) async {
    try {
      await _db.collection("items").doc(itemId).update(data);
    } catch (e) {
      // ignore: avoid_print
      print("❌ Firestore updateItem error: $e");
      rethrow;
    }
  }

  Future<void> deleteItem(String itemId) async {
    try {
      await _db.collection("items").doc(itemId).delete();
    } catch (e) {
      // ignore: avoid_print
      print("❌ Firestore deleteItem error: $e");
      rethrow;
    }
  }
}
