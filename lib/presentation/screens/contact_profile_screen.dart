import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/contact.dart';
import '../blocs/contact_bloc.dart';
import '../widgets/contact_avatar.dart';

@RoutePage()
class ContactProfileScreen extends StatefulWidget {
  final String contactId;

  const ContactProfileScreen({super.key, required this.contactId});

  @override
  State<ContactProfileScreen> createState() => _ContactProfileScreenState();
}

class _ContactProfileScreenState extends State<ContactProfileScreen> {
  // Guards against double-pop when both stream-update and ContactActionSuccess
  // fire in the same delete cycle (different event types run concurrently).
  bool _navigating = false;

  Future<void> _call(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _email(String email) async {
    final uri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _confirmDelete(BuildContext context, Contact contact) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Contact',
            style: TextStyle(fontWeight: FontWeight.w600)),
        content: Text(
          'Are you sure you want to delete "${contact.name}"?\nThis action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel',
                style: TextStyle(color: Color(0xFF5f6368))),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFea4335),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<ContactBloc>().add(ContactDeleted(contact.id));
    }
  }

  void _popOnce() {
    if (_navigating) return;
    _navigating = true;
    context.maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ContactBloc, ContactState>(
      listenWhen: (prev, curr) {
        // Show a snackbar for any failed action.
        if (curr is ContactActionFailure) return true;
        // Pop only when the contact disappears from a real data update —
        // this is the correct signal for deletion via the Firestore stream.
        // We intentionally ignore ContactActionSuccess here; it fires for
        // edits too, and we want to stay on this screen after an edit.
        if (prev is ContactLoaded && curr is ContactLoaded) {
          return prev.findById(widget.contactId) != null &&
              curr.findById(widget.contactId) == null;
        }
        return false;
      },
      listener: (context, state) {
        if (state is ContactActionFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red[700],
            ),
          );
        } else {
          // Contact disappeared from the stream (deleted) — go back.
          _popOnce();
        }
      },
      child: BlocBuilder<ContactBloc, ContactState>(
        // Ignore transient action states so the profile doesn't flash a
        // loader between ContactActionSuccess and the next ContactLoaded.
        buildWhen: (prev, curr) =>
            curr is! ContactActionSuccess && curr is! ContactActionFailure,
        builder: (context, state) {
          if (state is! ContactLoaded) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final contact = state.findById(widget.contactId);
          if (contact == null) {
            // Contact just deleted; listener will pop — show brief loader.
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return _ProfileView(
            contact: contact,
            onCall: _call,
            onEmail: _email,
            onDelete: (ctx) => _confirmDelete(ctx, contact),
          );
        },
      ),
    );
  }
}

class _ProfileView extends StatelessWidget {
  final Contact contact;
  final Future<void> Function(String) onCall;
  final Future<void> Function(String) onEmail;
  final Future<void> Function(BuildContext) onDelete;

  const _ProfileView({
    required this.contact,
    required this.onCall,
    required this.onEmail,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final avatarColor = AppTheme.avatarColorForName(contact.name);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: avatarColor,
            foregroundColor: Colors.white,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit',
                onPressed: () =>
                    context.pushRoute(AddEditContactRoute(contact: contact)),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                tooltip: 'Delete',
                onPressed: () => onDelete(context),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: Container(
                color: avatarColor,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Hero(
                      tag: 'avatar_${contact.id}',
                      child: ContactAvatar(
                        contact: contact,
                        radius: 52,
                        fontSize: 42,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      contact.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _QuickAction(
                        icon: Icons.phone_rounded,
                        label: 'Call',
                        color: avatarColor,
                        onTap: () => onCall(contact.phone),
                      ),
                      const SizedBox(width: 24),
                      if (contact.email != null) ...[
                        _QuickAction(
                          icon: Icons.email_outlined,
                          label: 'Email',
                          color: avatarColor,
                          onTap: () => onEmail(contact.email!),
                        ),
                        const SizedBox(width: 24),
                      ],
                      _QuickAction(
                        icon: contact.isFavorite
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        label: contact.isFavorite ? 'Unfavorite' : 'Favorite',
                        color: contact.isFavorite
                            ? const Color(0xFFfbbc04)
                            : avatarColor,
                        onTap: () => context.read<ContactBloc>().add(
                              ContactFavoriteToggled(
                                contact.id,
                                isFavorite: !contact.isFavorite,
                              ),
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _InfoCard(
                    children: [
                      _InfoRow(
                        icon: Icons.phone_outlined,
                        label: 'Mobile',
                        value: contact.phone,
                        onTap: () => onCall(contact.phone),
                        actionIcon: Icons.call_rounded,
                        actionColor: avatarColor,
                      ),
                      if (contact.email != null) ...[
                        const _Divider(),
                        _InfoRow(
                          icon: Icons.email_outlined,
                          label: 'Email',
                          value: contact.email!,
                          onTap: () => onEmail(contact.email!),
                        ),
                      ],
                      if (contact.address != null) ...[
                        const _Divider(),
                        _InfoRow(
                          icon: Icons.location_on_outlined,
                          label: 'Address',
                          value: contact.address!,
                        ),
                      ],
                      if (contact.notes != null) ...[
                        const _Divider(),
                        _InfoRow(
                          icon: Icons.notes_rounded,
                          label: 'Notes',
                          value: contact.notes!,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;

  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFe0e0e0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;
  final IconData? actionIcon;
  final Color? actionColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
    this.actionIcon,
    this.actionColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: const Color(0xFF9aa0a6)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF9aa0a6),
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Color(0xFF202124),
                    ),
                  ),
                ],
              ),
            ),
            if (actionIcon != null)
              IconButton(
                icon: Icon(actionIcon, color: actionColor, size: 22),
                onPressed: onTap,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, indent: 52, color: Color(0xFFF1F3F4));
  }
}
