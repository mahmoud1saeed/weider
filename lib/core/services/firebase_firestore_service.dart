import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:weider/core/exceptions.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

class FirebaseFirestoreService {
  final FirebaseFirestore firestore;

  FirebaseFirestoreService({required this.firestore});

  static const String usersCollection = 'users';

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      firestore.collection(usersCollection);

  void _ensureAuthenticated() {
    if (FirebaseAuth.instance.currentUser == null) {
      throw FirebaseAuthException(
        code: 'unauthenticated',
        message: 'User must be authenticated.',
      );
    }
  }

  Future<void> addOneUserToCollection(UserModel user) async {
    try {
      _ensureAuthenticated();

      await _usersCollection.doc(user.id).set(user.toJson());
    } on FirebaseAuthException {
      rethrow;
    } on FirebaseException catch (e) {
      throw FirestoreException('Failed to add user: ${e.message}', e.code);
    }
  }

  Future<void> addUsersToCollection(List<UserModel> users) async {
    try {
      _ensureAuthenticated();

      final batch = firestore.batch();

      for (final user in users) {
        final doc = _usersCollection.doc(user.id);
        batch.set(doc, user.toJson());
      }

      await batch.commit();
    } on FirebaseAuthException {
      rethrow;
    } on FirebaseException catch (e) {
      throw FirestoreException('Failed to add users: ${e.message}', e.code);
    }
  }

  Future<List<UserModel>> getAllUsers() async {
    try {
      _ensureAuthenticated();

      final snap = await _usersCollection.get();

      return snap.docs.map((doc) => UserModel.fromJson(doc.data())).toList();
    } on FirebaseAuthException {
      rethrow;
    } on FirebaseException catch (e) {
      throw FirestoreException('Failed to get users: ${e.message}', e.code);
    }
  }

  Future<List<UserModel>> getFilteredUsers(String userName) async {
    try {
      _ensureAuthenticated();

      final snapshot = await _usersCollection
          .where('name', isEqualTo: userName)
          .get();

      return snapshot.docs.map((doc) => UserModel.fromJson(doc.data())).toList();
    } on FirebaseAuthException {
      rethrow;
    } on FirebaseException catch (e) {
      throw FirestoreException(
        'Failed to get filtered users: ${e.message}',
        e.code,
      );
    }
  }

  Future<UserModel?> getOneUser(String userId) async {
    try {
      _ensureAuthenticated();

      final doc = await _usersCollection.doc(userId).get();

      if (!doc.exists) {
        return null;
      }

      return UserModel.fromJson(doc.data()!);
    } on FirebaseAuthException {
      rethrow;
    } on FirebaseException catch (e) {
      throw FirestoreException('Failed to get user: ${e.message}', e.code);
    }
  }

  Future<UserModel?> removeOneUser(String userId) async {
    try {
      _ensureAuthenticated();

      final doc = await _usersCollection.doc(userId).get();

      if (!doc.exists) {
        return null;
      }

      final user = UserModel.fromJson(doc.data()!);

      await _usersCollection.doc(userId).delete();

      return user;
    } on FirebaseAuthException {
      rethrow;
    } on FirebaseException catch (e) {
      throw FirestoreException('Failed to remove user: ${e.message}', e.code);
    }
  }

  Future<List<UserModel>> removeAllUsers() async {
    try {
      _ensureAuthenticated();

      final snapshot = await _usersCollection.get();

      final users = snapshot.docs
          .map((doc) => UserModel.fromJson(doc.data()))
          .toList();

      final batch = firestore.batch();

      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();

      return users;
    } on FirebaseAuthException {
      rethrow;
    } on FirebaseException catch (e) {
      throw FirestoreException(
        'Failed to remove all users: ${e.message}',
        e.code,
      );
    }
  }
}
