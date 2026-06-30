import '../repositories/contact_repository.dart';

class ToggleFavorite {
  final ContactRepository repository;
  ToggleFavorite(this.repository);

  Future<void> call(String id, bool isFavorite) =>
      repository.toggleFavorite(id, isFavorite);
}
