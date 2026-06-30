import 'package:auto_route/auto_route.dart';
import 'package:contact_manage/domain/entities/contact.dart';
import 'package:contact_manage/presentation/screens/add_edit_contact_screen.dart';
import 'package:contact_manage/presentation/screens/contact_profile_screen.dart';
import 'package:contact_manage/presentation/screens/home_screen.dart';
import 'package:flutter/material.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
        AutoRoute(page: HomeRoute.page, initial: true,path: '/'),
        CustomRoute(
          page: ContactProfileRoute.page,
          transitionsBuilder: _slideFromRight,
          durationInMilliseconds: 280,
          reverseDurationInMilliseconds: 250,
          path: '/contact/:id',
        ),
        CustomRoute(
          page: AddEditContactRoute.page,
          transitionsBuilder: _slideFromRight,
          durationInMilliseconds: 280,
          reverseDurationInMilliseconds: 250,
          path: "/add-edit-contact",
        ),
      ];
}

Widget _slideFromRight(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) =>
    SlideTransition(
      position: Tween(
        begin: const Offset(1.0, 0.0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
      child: child,
    );
