import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:contact_manage/data/datasources/contact_local_datasource.dart';
import 'package:contact_manage/data/datasources/contact_remote_datasource.dart';
import 'package:contact_manage/data/repositories/contact_repository_impl.dart';
import 'package:contact_manage/domain/repositories/contact_repository.dart';
import 'package:contact_manage/domain/usecases/add_contact.dart';
import 'package:contact_manage/domain/usecases/delete_contact.dart';
import 'package:contact_manage/domain/usecases/get_contacts.dart';
import 'package:contact_manage/domain/usecases/get_favorites.dart';
import 'package:contact_manage/domain/usecases/toggle_favorite.dart';
import 'package:contact_manage/domain/usecases/update_contact.dart';
import 'package:contact_manage/presentation/blocs/contact_bloc.dart';
import 'package:get_it/get_it.dart';

final sl = GetIt.instance;

class AppInjector {
  static Future<void> setup() async {
    // Data sources
    sl.registerLazySingleton<ContactRemoteDataSource>(
      () => ContactRemoteDataSource(FirebaseFirestore.instance),
    );
    sl.registerLazySingleton<ContactLocalDataSource>(
      () => ContactLocalDataSource(),
    );

    // Repository
    sl.registerLazySingleton<ContactRepository>(
      () => ContactRepositoryImpl(sl(), sl()),
    );

    // Use cases
    sl.registerLazySingleton(() => GetContacts(sl()));
    sl.registerLazySingleton(() => GetFavorites(sl()));
    sl.registerLazySingleton(() => AddContact(sl()));
    sl.registerLazySingleton(() => UpdateContact(sl()));
    sl.registerLazySingleton(() => DeleteContact(sl()));
    sl.registerLazySingleton(() => ToggleFavorite(sl()));

    // Bloc
    sl.registerFactory(
      () => ContactBloc(
        getContacts: sl(),
        getFavorites: sl(),
        addContact: sl(),
        updateContact: sl(),
        deleteContact: sl(),
        toggleFavorite: sl(),
      ),
    );
  }
}
