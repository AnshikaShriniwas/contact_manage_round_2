part of 'contact_bloc.dart';

abstract class ContactState extends Equatable {
  const ContactState();
  @override
  List<Object?> get props => [];
}

class ContactInitial extends ContactState {}

class ContactLoading extends ContactState {}

class ContactLoaded extends ContactState {
  final List<Contact> allContacts;
  final List<Contact> favorites;
  final String searchQuery;

  const ContactLoaded({
    required this.allContacts,
    required this.favorites,
    this.searchQuery = '',
  });

  List<Contact> get filteredContacts {
    if (searchQuery.isEmpty) return allContacts;
    final q = searchQuery.toLowerCase();
    return allContacts
        .where(
          (c) =>
              c.name.toLowerCase().contains(q) ||
              c.phone.contains(q),
        )
        .toList();
  }

  Contact? findById(String id) {
    for (final c in allContacts) {
      if (c.id == id) return c;
    }
    return null;
  }

  ContactLoaded copyWith({
    List<Contact>? allContacts,
    List<Contact>? favorites,
    String? searchQuery,
  }) {
    return ContactLoaded(
      allContacts: allContacts ?? this.allContacts,
      favorites: favorites ?? this.favorites,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [allContacts, favorites, searchQuery];
}

class ContactError extends ContactState {
  final String message;
  const ContactError(this.message);
  @override
  List<Object?> get props => [message];
}

/// Emitted briefly after add / update / delete completes successfully.
/// Screens listen for this to trigger navigation.
class ContactActionSuccess extends ContactState {}

/// Emitted when an add / update / delete operation fails.
class ContactActionFailure extends ContactState {
  final String message;
  const ContactActionFailure(this.message);
  @override
  List<Object?> get props => [message];
}
