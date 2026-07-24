import 'dart:io';

import 'package:flutter/material.dart';

class CustomerAvatar extends StatelessWidget {
  const CustomerAvatar({
    required this.name,
    this.photoPath,
    this.radius = 24,
    super.key,
  });

  final String name;
  final String? photoPath;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final String initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .take(2)
        .map((String part) => part[0].toUpperCase())
        .join();
    final String? path = photoPath;
    return Semantics(
      image: true,
      label: '$name profile photo',
      child: CircleAvatar(
        radius: radius,
        foregroundImage: path == null || path.isEmpty
            ? null
            : FileImage(File(path)),
        child: Text(initials.isEmpty ? '?' : initials),
      ),
    );
  }
}
