import 'package:flutter/material.dart';
import '../../domain/entities/contact.dart';
import 'contact_avatar.dart';

class ContactListTile extends StatelessWidget {
  final Contact contact;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;

  const ContactListTile({
    super.key,
    required this.contact,
    required this.onTap,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Hero(
        tag: 'avatar_${contact.id}',
        child: ContactAvatar(contact: contact),
      ),
      title: Text(
        contact.name,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 15,
          color: Color(0xFF202124),
        ),
      ),
      subtitle: Text(
        contact.phone,
        style: const TextStyle(
          fontSize: 13,
          color: Color(0xFF5f6368),
        ),
      ),
      trailing: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (child, animation) => ScaleTransition(
          scale: animation,
          child: child,
        ),
        child: IconButton(
          key: ValueKey(contact.isFavorite),
          icon: Icon(
            contact.isFavorite
                ? Icons.star_rounded
                : Icons.star_outline_rounded,
            color: contact.isFavorite
                ? const Color(0xFFfbbc04)
                : const Color(0xFF9aa0a6),
          ),
          onPressed: onFavoriteToggle,
          tooltip: contact.isFavorite
              ? 'Remove from favorites'
              : 'Add to favorites',
        ),
      ),
      onTap: onTap,
    );
  }
}
