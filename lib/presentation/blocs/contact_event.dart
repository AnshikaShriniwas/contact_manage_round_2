part of 'contact_bloc.dart';

abstract class ContactEvent extends Equatable {
  const ContactEvent();
  @override
  List<Object?> get props => [];
}

/// Start stream subscriptions — dispatched once on app start.
class ContactStarted extends ContactEvent {}

/// Internal — fired when the contacts Firestore stream emits an error.
/// Using an event (not direct emit) so errors survive after _onStarted returns.
class _ContactsStreamError extends ContactEvent {
  final String message;
  const _ContactsStreamError(this.message);
  @override
  List<Object?> get props => [message];
}

/// Internal — fired when the contacts Firestore stream emits.
class _ContactsStreamUpdated extends ContactEvent {
  final List<Contact> contacts;
  const _ContactsStreamUpdated(this.contacts);
  @override
  List<Object?> get props => [contacts];
}

/// Internal — fired when the favorites Firestore stream emits.
class _FavoritesStreamUpdated extends ContactEvent {
  final List<Contact> favorites;
  const _FavoritesStreamUpdated(this.favorites);
  @override
  List<Object?> get props => [favorites];
}

class ContactAdded extends ContactEvent {
  final Contact contact;
  const ContactAdded(this.contact);
  @override
  List<Object?> get props => [contact];
}

class ContactUpdated extends ContactEvent {
  final Contact contact;
  const ContactUpdated(this.contact);
  @override
  List<Object?> get props => [contact];
}

class ContactDeleted extends ContactEvent {
  final String id;
  const ContactDeleted(this.id);
  @override
  List<Object?> get props => [id];
}

class ContactFavoriteToggled extends ContactEvent {
  final String id;
  final bool isFavorite;
  const ContactFavoriteToggled(this.id, {required this.isFavorite});
  @override
  List<Object?> get props => [id, isFavorite];
}

class ContactSearchChanged extends ContactEvent {
  final String query;
  const ContactSearchChanged(this.query);
  @override
  List<Object?> get props => [query];
}
