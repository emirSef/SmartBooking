import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class AdminPageLayout extends StatelessWidget {
  const AdminPageLayout({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppTheme.pagePadding),
    this.scrollable = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: padding,
      child: child,
    );

    if (scrollable) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: content,
            ),
          );
        },
      );
    }

    return content;
  }
}
