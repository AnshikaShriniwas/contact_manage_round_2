import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:contact_manage/core/router/app_router.dart';
import 'package:contact_manage/data/datasources/contact_local_datasource.dart';
import 'package:contact_manage/data/datasources/contact_remote_datasource.dart';
import 'package:contact_manage/data/repositories/contact_repository_impl.dart';
import 'package:contact_manage/domain/usecases/add_contact.dart';
import 'package:contact_manage/domain/usecases/delete_contact.dart';
import 'package:contact_manage/domain/usecases/get_contacts.dart';
import 'package:contact_manage/domain/usecases/get_favorites.dart';
import 'package:contact_manage/domain/usecases/toggle_favorite.dart';
import 'package:contact_manage/domain/usecases/update_contact.dart';
import 'package:contact_manage/presentation/blocs/contact_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';

final _appRouter = AppRouter();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ContactsApp());
}

class ContactsApp extends StatelessWidget {
  const ContactsApp({super.key});

  @override
  Widget build(BuildContext context) {
    final remote = ContactRemoteDataSource(FirebaseFirestore.instance);
    final local = ContactLocalDataSource();
    final repository = ContactRepositoryImpl(remote, local);

    return BlocProvider(
      create: (_) => ContactBloc(
        getContacts: GetContacts(repository),
        getFavorites: GetFavorites(repository),
        addContact: AddContact(repository),
        updateContact: UpdateContact(repository),
        deleteContact: DeleteContact(repository),
        toggleFavorite: ToggleFavorite(repository),
      )..add(ContactStarted()),
      child: MaterialApp.router(
        title: 'Contacts',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: _appRouter.config(),
      ),
    );
  }
}
