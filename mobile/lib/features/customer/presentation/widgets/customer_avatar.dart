import 'dart:io';

import 'package:flutter/material.dart';

class CustomerAvatar extends StatelessWidget {
  const CustomerAvatar({
    required this.name,
    this.photoPath,
    this.radius = 24,
    this.onTap,
    this.showEditBadge = false,
    super.key,
  });

  final String name;
  final String? photoPath;
  final double radius;
  final VoidCallback? onTap;
  final bool showEditBadge;

  @override
  Widget build(BuildContext context) {
    final String initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .take(2)
        .map((String part) => part[0].toUpperCase())
        .join();

    final bool hasValidFile = photoPath != null &&
        photoPath!.isNotEmpty &&
        File(photoPath!).existsSync();

    Widget avatarContent;

    if (hasValidFile) {
      avatarContent = CircleAvatar(
        radius: radius,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        foregroundImage: FileImage(File(photoPath!)),
        onForegroundImageError: (exception, stackTrace) {
          debugPrint('CustomerAvatar image load error: $exception');
        },
        child: _buildInitialsText(context, initials),
      );
    } else {
      avatarContent = CircleAvatar(
        radius: radius,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: _buildInitialsText(context, initials),
      );
    }

    if (showEditBadge) {
      avatarContent = Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          avatarContent,
          Positioned(
            right: 0,
            bottom: 0,
            child: CircleAvatar(
              radius: radius * 0.3,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Icon(
                Icons.camera_alt,
                size: radius * 0.35,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
          ),
        ],
      );
    }

    if (onTap != null) {
      avatarContent = InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius * 2),
        child: avatarContent,
      );
    }

    return Semantics(
      image: true,
      label: '$name profile photo',
      button: onTap != null,
      child: avatarContent,
    );
  }

  Widget _buildInitialsText(BuildContext context, String initials) {
    return Text(
      initials.isEmpty ? '?' : initials,
      style: TextStyle(
        fontSize: radius * 0.75,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    );
  }
}
