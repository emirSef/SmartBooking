import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'app_card.dart';

class AdminTableContainer extends StatelessWidget {
  const AdminTableContainer({
    super.key,
    required this.child,
    this.minWidth = 960,
    this.padding = EdgeInsets.zero,
    this.header,
  });

  final Widget child;
  final double minWidth;
  final EdgeInsetsGeometry padding;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: header!,
            ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: minWidth),
              child: Padding(
                padding: padding,
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared table heading row styling used inside [DataTable].
Color get adminTableHeadingColor => AppTheme.tableHeader;
