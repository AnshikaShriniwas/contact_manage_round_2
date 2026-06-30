// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [AddEditContactScreen]
class AddEditContactRoute extends PageRouteInfo<AddEditContactRouteArgs> {
  AddEditContactRoute({
    Key? key,
    Contact? contact,
    List<PageRouteInfo>? children,
  }) : super(
         AddEditContactRoute.name,
         args: AddEditContactRouteArgs(key: key, contact: contact),
         initialChildren: children,
       );

  static const String name = 'AddEditContactRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AddEditContactRouteArgs>(
        orElse: () => const AddEditContactRouteArgs(),
      );
      return AddEditContactScreen(key: args.key, contact: args.contact);
    },
  );
}

class AddEditContactRouteArgs {
  const AddEditContactRouteArgs({this.key, this.contact});

  final Key? key;

  final Contact? contact;

  @override
  String toString() {
    return 'AddEditContactRouteArgs{key: $key, contact: $contact}';
  }
}

/// generated route for
/// [ContactProfileScreen]
class ContactProfileRoute extends PageRouteInfo<ContactProfileRouteArgs> {
  ContactProfileRoute({
    Key? key,
    required String contactId,
    List<PageRouteInfo>? children,
  }) : super(
         ContactProfileRoute.name,
         args: ContactProfileRouteArgs(key: key, contactId: contactId),
         initialChildren: children,
       );

  static const String name = 'ContactProfileRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ContactProfileRouteArgs>();
      return ContactProfileScreen(key: args.key, contactId: args.contactId);
    },
  );
}

class ContactProfileRouteArgs {
  const ContactProfileRouteArgs({this.key, required this.contactId});

  final Key? key;

  final String contactId;

  @override
  String toString() {
    return 'ContactProfileRouteArgs{key: $key, contactId: $contactId}';
  }
}

/// generated route for
/// [HomeScreen]
class HomeRoute extends PageRouteInfo<void> {
  const HomeRoute({List<PageRouteInfo>? children})
    : super(HomeRoute.name, initialChildren: children);

  static const String name = 'HomeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const HomeScreen();
    },
  );
}
