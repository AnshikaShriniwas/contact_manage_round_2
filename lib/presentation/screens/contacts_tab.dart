import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/router/app_router.dart';
import '../blocs/contact_bloc.dart';
import '../widgets/contact_list_tile.dart';

class ContactsTab extends StatefulWidget {
  const ContactsTab({super.key});

  @override
  State<ContactsTab> createState() => _ContactsTabState();
}

class _ContactsTabState extends State<ContactsTab> {
  final _isSearching = ValueNotifier<bool>(false);
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _isSearching.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _stopSearch() {
    _isSearching.value = false;
    _searchController.clear();
    context.read<ContactBloc>().add(const ContactSearchChanged(''));
  }

  @override
  Widget build(BuildContext context) {
    // `child` is built once and reused — BlocBuilder won't rebuild on search toggle.
    return ValueListenableBuilder<bool>(
      valueListenable: _isSearching,
      child: BlocBuilder<ContactBloc, ContactState>(
        buildWhen: (prev, curr) =>
            curr is! ContactActionSuccess && curr is! ContactActionFailure,
        builder: (context, state) {
          if (state is ContactError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.cloud_off_rounded,
                    size: 64,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () =>
                        context.read<ContactBloc>().add(ContactStarted()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (state is ContactLoaded) {
            return _buildList(context, state);
          }
          return const _ContactSkeleton();
        },
      ),
      builder: (context, searching, body) => Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: searching
            ? _SearchActiveBar(
                controller: _searchController,
                onStop: _stopSearch,
                onSearch: (q) =>
                    context.read<ContactBloc>().add(ContactSearchChanged(q)),
              )
            : _DefaultAppBar(onStart: () => _isSearching.value = true),
        body: body!,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.pushRoute(AddEditContactRoute()),
          icon: const Icon(Icons.person_add_rounded),
          label: const Text(
            'New Contact',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, ContactLoaded state) {
    final contacts = state.filteredContacts;

    if (contacts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              state.searchQuery.isNotEmpty
                  ? Icons.search_off_rounded
                  : Icons.people_outline_rounded,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              state.searchQuery.isNotEmpty
                  ? 'No contacts found'
                  : 'No contacts yet',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            if (state.searchQuery.isEmpty)
              Text(
                'Tap + to add your first contact',
                style: TextStyle(fontSize: 14, color: Colors.grey[400]),
              ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 100),
      itemCount: contacts.length,
      itemBuilder: (context, index) {
        final contact = contacts[index];
        final showHeader =
            index == 0 ||
            contacts[index].name[0].toUpperCase() !=
                contacts[index - 1].name[0].toUpperCase();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showHeader)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text(
                  contact.name[0].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1a73e8),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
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
            if (index < contacts.length - 1)
              const Divider(height: 1, indent: 72, endIndent: 16),
          ],
        );
      },
    );
  }
}

// ── Default AppBar: bold title + tappable search pill ────────────────────────

class _DefaultAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onStart;

  const _DefaultAppBar({required this.onStart});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 60.0);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      title: const Text(
        'Contacts',
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: Color(0xFF202124),
          letterSpacing: -0.5,
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: GestureDetector(
            onTap: onStart,
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F3F4),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: const Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    color: Color(0xFF5f6368),
                    size: 20,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Search contacts',
                    style: TextStyle(color: Color(0xFF9aa0a6), fontSize: 15),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Search-active AppBar: back arrow + inline search pill ────────────────────

class _SearchActiveBar extends StatelessWidget implements PreferredSizeWidget {
  final TextEditingController controller;
  final VoidCallback onStop;
  final ValueChanged<String> onSearch;

  const _SearchActiveBar({
    required this.controller,
    required this.onStop,
    required this.onSearch,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 60.0);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,

      // leading: IconButton(
      //   icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF5f6368)),
      //   tooltip: 'Exit search',
      //   onPressed: onStop,
      // ),
      title: const Text(
        'Contacts',
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: Color(0xFF202124),
          letterSpacing: -0.5,
        ),
      ),
      //const Text(
      //   'Search',
      //   style: TextStyle(
      //     fontSize: 17,
      //     fontWeight: FontWeight.w400,
      //     color: Color(0xFF9aa0a6),
      //   ),
      // ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3F4),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.search_rounded,
                  color: Color(0xFF9aa0a6),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: controller,
                    autofocus: true,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Color(0xFF202124),
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Search contacts...',
                      hintStyle: TextStyle(
                        color: Color(0xFF9aa0a6),
                        fontSize: 15,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: onSearch,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    controller.clear();
                    onSearch('');
                  },
                  child: const Icon(
                    Icons.close_rounded,
                    color: Color(0xFF9aa0a6),
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Skeleton ─────────────────────────────────────────────────────────────────

class _ContactSkeleton extends StatelessWidget {
  const _ContactSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 100),
      itemCount: 8,
      itemBuilder: (context, index) => _SkeletonTile(index: index),
    );
  }
}

class _SkeletonTile extends StatelessWidget {
  final int index;

  const _SkeletonTile({required this.index});

  @override
  Widget build(BuildContext context) {
    final nameWidth = 80.0 + (index % 4) * 28.0;
    final phoneWidth = 60.0 + (index % 3) * 20.0;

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
                width: phoneWidth,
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
  }
}
