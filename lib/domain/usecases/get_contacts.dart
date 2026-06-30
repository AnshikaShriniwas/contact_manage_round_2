import '../entities/contact.dart';
import '../repositories/contact_repository.dart';

class GetContacts {
  final ContactRepository repository;
  GetContacts(this.repository);

  Stream<List<Contact>> call() => repository.getContacts();
}
