import 'package:flutter/material.dart';

import 'app_card.dart';
import 'section_header.dart';

class AdminFilterBar extends StatelessWidget {
  const AdminFilterBar({
    super.key,
    required this.children,
    this.title = 'Filters',
    this.showTitle = false,
    this.trailing,
  });

  final List<Widget> children;
  final String title;
  final bool showTitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showTitle) ...[
            SectionHeader(title: title, action: trailing),
            const SizedBox(height: 16),
          ],
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
          ),
        ],
      ),
    );
  }
}

/// Standard spacing between stacked page sections.
const kSectionSpacing = SizedBox(height: 20);

/// Standard gap between filter controls and content below.
const kFilterContentSpacing = SizedBox(height: 20);
