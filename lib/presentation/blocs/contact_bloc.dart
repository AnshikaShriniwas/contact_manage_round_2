import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../core/extensions/string_extensions.dart';
import '../../domain/entities/contact.dart';
import '../../domain/usecases/add_contact.dart';
import '../../domain/usecases/delete_contact.dart';
import '../../domain/usecases/get_contacts.dart';
import '../../domain/usecases/get_favorites.dart';
import '../../domain/usecases/toggle_favorite.dart';
import '../../domain/usecases/update_contact.dart';

part 'contact_event.dart';
part 'contact_state.dart';

class ContactBloc extends Bloc<ContactEvent, ContactState> {
  final GetContacts getContacts;
  final GetFavorites getFavorites;
  final AddContact addContact;
  final UpdateContact updateContact;
  final DeleteContact deleteContact;
  final ToggleFavorite toggleFavorite;

  StreamSubscription<List<Contact>>? _contactsSub;
  StreamSubscription<List<Contact>>? _favoritesSub;

  // Holds the latest favorites so they survive the race where
  // _FavoritesStreamUpdated fires before _ContactsStreamUpdated has
  // transitioned state from ContactLoading to ContactLoaded.
  List<Contact> _latestFavorites = const [];

  ContactBloc({
    required this.getContacts,
    required this.getFavorites,
    required this.addContact,
    required this.updateContact,
    required this.deleteContact,
    required this.toggleFavorite,
  }) : super(ContactInitial()) {
    on<ContactStarted>(_onStarted);
    on<_ContactsStreamUpdated>(_onContactsStreamUpdated);
    on<_FavoritesStreamUpdated>(_onFavoritesStreamUpdated);
    on<_ContactsStreamError>(_onStreamError);
    on<ContactAdded>(_onAdded);
    on<ContactUpdated>(_onUpdated);
    on<ContactDeleted>(_onDeleted);
    on<ContactFavoriteToggled>(_onFavoriteToggled);
    on<ContactSearchChanged>(_onSearchChanged);
  }

  void _onStarted(ContactStarted event, Emitter<ContactState> emit) {
    emit(ContactLoading());
    _latestFavorites = const [];

    _contactsSub?.cancel();
    _favoritesSub?.cancel();

    // Errors are routed through _ContactsStreamError so they survive after
    // this synchronous handler's Emitter is marked done.
    _contactsSub = getContacts().listen(
      (contacts) => add(_ContactsStreamUpdated(contacts)),
      onError: (_) =>
          add(const _ContactsStreamError('Failed to load contacts.')),
    );

    _favoritesSub = getFavorites().listen(
      (favorites) => add(_FavoritesStreamUpdated(favorites)),
    );
  }

  void _onStreamError(_ContactsStreamError event, Emitter<ContactState> emit) {
    emit(ContactError(event.message));
  }

  void _onContactsStreamUpdated(
    _ContactsStreamUpdated event,
    Emitter<ContactState> emit,
  ) {
    final loaded = state is ContactLoaded ? state as ContactLoaded : null;
    emit(
      ContactLoaded(
        allContacts: event.contacts,
        favorites: loaded?.favorites ?? _latestFavorites,
        searchQuery: loaded?.searchQuery ?? '',
      ),
    );
  }

  void _onFavoritesStreamUpdated(
    _FavoritesStreamUpdated event,
    Emitter<ContactState> emit,
  ) {
    _latestFavorites = event.favorites;
    if (state is ContactLoaded) {
      emit((state as ContactLoaded).copyWith(favorites: event.favorites));
    }
  }

  Future<void> _onAdded(ContactAdded event, Emitter<ContactState> emit) async {
    final validationError = _validate(event.contact.phone, event.contact.email);
    if (validationError != null) {
      emit(ContactActionFailure(validationError));
      return;
    }
    try {
      final contact = event.contact.copyWith(id: const Uuid().v4());
      await addContact(contact);
      // Capture the current loaded state before emitting success so we can
      // immediately restore it.  Without this, ContactActionSuccess lingers
      // as the active state until the Firestore stream fires, causing any
      // screen that mounts in that window to render a blank loader.
      final prevLoaded = state is ContactLoaded ? state as ContactLoaded : null;
      emit(ContactActionSuccess());
      if (prevLoaded != null) emit(prevLoaded);
    } catch (_) {
      emit(const ContactActionFailure('Failed to add contact.'));
    }
  }

  Future<void> _onUpdated(
    ContactUpdated event,
    Emitter<ContactState> emit,
  ) async {
    final validationError = _validate(event.contact.phone, event.contact.email);
    if (validationError != null) {
      emit(ContactActionFailure(validationError));
      return;
    }
    try {
      await updateContact(event.contact);
      final prevLoaded = state is ContactLoaded ? state as ContactLoaded : null;
      emit(ContactActionSuccess());
      if (prevLoaded != null) emit(prevLoaded);
    } catch (_) {
      emit(const ContactActionFailure('Failed to update contact.'));
    }
  }

  /// Returns an error message string if validation fails, null if valid.
  /// Uses [StringValidation] extensions so the same rules apply everywhere.
  String? _validate(String phone, String? email) {
    if (!phone.isValidPhone) return 'Phone number must be exactly 10 digits.';
    if (email != null && email.isNotEmpty && !email.isValidEmail) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  Future<void> _onDeleted(
    ContactDeleted event,
    Emitter<ContactState> emit,
  ) async {
    try {
      await deleteContact(event.id);
      final prevLoaded = state is ContactLoaded ? state as ContactLoaded : null;
      emit(ContactActionSuccess());
      // Re-emitting prevLoaded ensures the state transitions back to
      // ContactLoaded(old) before the Firestore stream fires ContactLoaded(new
      // without the deleted contact).  This keeps the listenWhen in
      // ContactProfileScreen working: it needs both prev and curr to be
      // ContactLoaded to detect the contact disappearing.
      if (prevLoaded != null) emit(prevLoaded);
    } catch (_) {
      emit(const ContactActionFailure('Failed to delete contact.'));
    }
  }

  Future<void> _onFavoriteToggled(
    ContactFavoriteToggled event,
    Emitter<ContactState> emit,
  ) async {
    try {
      await toggleFavorite(event.id, event.isFavorite);
    } catch (_) {
      emit(const ContactActionFailure('Failed to update favorite.'));
    }
  }

  void _onSearchChanged(
    ContactSearchChanged event,
    Emitter<ContactState> emit,
  ) {
    if (state is ContactLoaded) {
      emit((state as ContactLoaded).copyWith(searchQuery: event.query));
    }
  }

  @override
  Future<void> close() {
    _contactsSub?.cancel();
    _favoritesSub?.cancel();
    return super.close();
  }
}
