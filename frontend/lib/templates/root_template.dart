import 'package:flutter/material.dart';

import '../widgets/navigation.dart';

class RootTemplate extends StatelessWidget {
  final Widget child;

  const RootTemplate({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ResponsiveNavBarPage(child: child);
  }
}
