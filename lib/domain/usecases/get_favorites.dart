import '../entities/contact.dart';
import '../repositories/contact_repository.dart';

class GetFavorites {
  final ContactRepository repository;
  GetFavorites(this.repository);

  Stream<List<Contact>> call() => repository.getFavorites();
}
