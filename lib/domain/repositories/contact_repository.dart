import '../entities/contact.dart';

abstract class ContactRepository {
  Stream<List<Contact>> getContacts();
  Stream<List<Contact>> getFavorites();
  Future<void> addContact(Contact contact);
  Future<void> updateContact(Contact contact);
  Future<void> deleteContact(String id);
  Future<void> toggleFavorite(String id, bool isFavorite);
}
