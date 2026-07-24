import 'package:flutter/material.dart';

class VasoolAppBar extends StatelessWidget implements PreferredSizeWidget {
  const VasoolAppBar({
    required this.title,
    this.actions,
    this.bottom,
    this.leading,
    super.key,
  });

  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final Widget? leading;
  final String title;

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) => AppBar(
    title: Text(title),
    leading: leading,
    actions: actions,
    bottom: bottom,
  );
}
