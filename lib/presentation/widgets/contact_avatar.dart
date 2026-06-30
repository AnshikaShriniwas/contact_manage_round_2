import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/contact.dart';

class ContactAvatar extends StatelessWidget {
  final Contact contact;
  final double radius;
  final double? fontSize;

  const ContactAvatar({
    super.key,
    required this.contact,
    this.radius = 24,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.avatarColorForName(contact.name);
    final initial =
        contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?';
    final computedFontSize = fontSize ?? radius * 0.75;

    return CircleAvatar(
      radius: radius,
      backgroundColor: color,
      child: Text(
        initial,
        style: TextStyle(
          color: Colors.white,
          fontSize: computedFontSize,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
      ),
    );
  }
}
