import 'package:contact_manage/domain/entities/contact.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ContactLocalDataSource {
  static const _boxName = 'contacts_cache';

  // Hive.openBox is idempotent — returns the already-open box on subsequent calls.
  Future<Box<Map>> get _box => Hive.openBox<Map>(_boxName);

  Future<List<Contact>> getAll() async {
    final box = await _box;
    return box.values
        .map((m) => _fromMap(Map<String, dynamic>.from(m)))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  Future<List<Contact>> getFavorites() async {
    final all = await getAll();
    return all.where((c) => c.isFavorite).toList();
  }

  // Replaces every cached row atomically — called on each Firestore snapshot.
  Future<void> upsertAll(List<Contact> contacts) async {
    final box = await _box;
    await box.clear();
    await box.putAll({for (final c in contacts) c.id: _toMap(c)});
  }

  Map<String, dynamic> _toMap(Contact c) => {
        'id': c.id,
        'name': c.name,
        'phone': c.phone,
        'email': c.email,
        'address': c.address,
        'notes': c.notes,
        'isFavorite': c.isFavorite,
      };

  Contact _fromMap(Map<String, dynamic> m) => Contact(
        id: m['id'] as String,
        name: m['name'] as String,
        phone: m['phone'] as String,
        email: m['email'] as String?,
        address: m['address'] as String?,
        notes: m['notes'] as String?,
        isFavorite: m['isFavorite'] as bool? ?? false,
      );
}
