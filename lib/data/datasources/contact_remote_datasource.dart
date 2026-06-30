import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:contact_manage/core/constants/app_constants.dart';
import '../models/contact_model.dart';

class ContactRemoteDataSource {
  final FirebaseFirestore _firestore;

  ContactRemoteDataSource(this._firestore);

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(AppConstants.contactsCollection);

  Stream<List<ContactModel>> getContacts() {
    return _col.orderBy('name').snapshots().map(
          (snap) => snap.docs
              .map((doc) => ContactModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<ContactModel>> getFavorites() {
    return _col
        .where('isFavorite', isEqualTo: true)
        .snapshots()
        .map((snap) {
      final contacts = snap.docs
          .map((doc) => ContactModel.fromMap(doc.data(), doc.id))
          .toList();
      contacts.sort((a, b) => a.name.compareTo(b.name));
      return contacts;
    });
  }

  Future<void> addContact(ContactModel contact) =>
      _col.doc(contact.id).set(contact.toMap());

  Future<void> updateContact(ContactModel contact) =>
      _col.doc(contact.id).update(contact.toMap());

  Future<void> deleteContact(String id) => _col.doc(id).delete();

  Future<void> toggleFavorite(String id, bool isFavorite) =>
      _col.doc(id).update({'isFavorite': isFavorite});
}
