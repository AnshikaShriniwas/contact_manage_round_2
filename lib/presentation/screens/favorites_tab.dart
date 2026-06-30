import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/router/app_router.dart';
import '../blocs/contact_bloc.dart';
import '../widgets/contact_list_tile.dart';

class FavoritesTab extends StatelessWidget {
  const FavoritesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star_rounded, color: Color(0xFFfbbc04), size: 22),
            SizedBox(width: 8),
            Text(
              'Favorites',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: Color(0xFF202124),
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ),
      body: BlocBuilder<ContactBloc, ContactState>(
        buildWhen: (prev, curr) =>
            curr is! ContactActionSuccess && curr is! ContactActionFailure,
        builder: (context, state) {
          if (state is ContactLoaded) {
            return _buildList(context, state);
          }
          // ContactInitial or ContactLoading: skeleton instead of spinner
          return const _FavoritesSkeleton();
        },
      ),
    );
  }

  Widget _buildList(BuildContext context, ContactLoaded state) {
    final favorites = state.favorites;

    if (favorites.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.star_outline_rounded, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'No favorites yet',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Star a contact to add it here',
              style: TextStyle(fontSize: 14, color: Colors.grey[400]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      itemCount: favorites.length,
      itemBuilder: (context, index) {
        final contact = favorites[index];
        return Column(
          children: [
            ContactListTile(
              contact: contact,
              onTap: () =>
                  context.pushRoute(ContactProfileRoute(contactId: contact.id)),
              onFavoriteToggle: () => context.read<ContactBloc>().add(
                    ContactFavoriteToggled(
                      contact.id,
                      isFavorite: !contact.isFavorite,
                    ),
                  ),
            ),
            if (index < favorites.length - 1)
              const Divider(height: 1, indent: 72, endIndent: 16),
          ],
        );
      },
    );
  }
}

class _FavoritesSkeleton extends StatelessWidget {
  const _FavoritesSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      itemCount: 5,
      itemBuilder: (context, index) {
        final nameWidth = 90.0 + (index % 3) * 30.0;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 13,
                    width: nameWidth,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Container(
                    height: 11,
                    width: 70,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
