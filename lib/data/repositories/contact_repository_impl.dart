import 'package:contact_manage/data/datasources/contact_local_datasource.dart';
import 'package:contact_manage/data/datasources/contact_remote_datasource.dart';
import 'package:contact_manage/data/models/contact_model.dart';
import 'package:contact_manage/domain/entities/contact.dart';
import 'package:contact_manage/domain/repositories/contact_repository.dart';

class ContactRepositoryImpl implements ContactRepository {
  final ContactRemoteDataSource _remote;
  final ContactLocalDataSource _local;

  ContactRepositoryImpl(this._remote, this._local);

  /// Emits the SQLite cache immediately so the UI is populated before
  /// Firestore delivers its first snapshot, then forwards every real-time
  /// Firestore update and writes it back to SQLite.
  @override
  Stream<List<Contact>> getContacts() async* {
    final cached = await _local.getAll();
    if (cached.isNotEmpty) yield cached;

    await for (final contacts in _remote.getContacts()) {
      await _local.upsertAll(contacts);
      yield contacts;
    }
  }

  /// Same cache-first strategy for favorites.  SQLite favorites stay fresh
  /// because upsertAll (called from getContacts) writes the full row
  /// including the is_favorite column on every Firestore snapshot.
  @override
  Stream<List<Contact>> getFavorites() async* {
    final cached = await _local.getFavorites();
    if (cached.isNotEmpty) yield cached;

    await for (final favorites in _remote.getFavorites()) {
      yield favorites;
    }
  }

  // Writes go to Firestore only — the SDK handles offline queuing and the
  // next real-time snapshot will automatically sync SQLite via upsertAll.
  @override
  Future<void> addContact(Contact contact) =>
      _remote.addContact(ContactModel.fromEntity(contact));

  @override
  Future<void> updateContact(Contact contact) =>
      _remote.updateContact(ContactModel.fromEntity(contact));

  @override
  Future<void> deleteContact(String id) => _remote.deleteContact(id);

  @override
  Future<void> toggleFavorite(String id, bool isFavorite) =>
      _remote.toggleFavorite(id, isFavorite);
}
