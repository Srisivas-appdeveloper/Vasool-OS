import 'package:flutter/material.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class FoundationLoadingPage extends StatelessWidget {
  const FoundationLoadingPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: AppLoadingIndicator(label: 'Vasool OS'));
}
