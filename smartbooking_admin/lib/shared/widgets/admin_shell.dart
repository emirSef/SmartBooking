import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class AdminShell extends StatelessWidget {
  const AdminShell({
    super.key,
    required this.title,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.onLogout,
    required this.userName,
    required this.child,
    this.portalSubtitle = 'Admin Portal',
    this.roleLabel = 'Administrator',
    this.destinations = defaultDestinations,
  });

  final String title;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onLogout;
  final String userName;
  final Widget child;
  final String portalSubtitle;
  final String roleLabel;
  final List<ShellNavItem> destinations;

  static const defaultDestinations = [
    ShellNavItem(icon: Icons.dashboard_outlined, label: 'Dashboard'),
    ShellNavItem(icon: Icons.event_note_outlined, label: 'Appointments'),
    ShellNavItem(icon: Icons.build_circle_outlined, label: 'Services'),
    ShellNavItem(icon: Icons.assessment_outlined, label: 'Reports'),
    ShellNavItem(icon: Icons.library_books_outlined, label: 'Reference Data'),
    ShellNavItem(icon: Icons.people_outline, label: 'Users'),
    ShellNavItem(icon: Icons.rate_review_outlined, label: 'Reviews'),
    ShellNavItem(icon: Icons.notifications_none_outlined, label: 'Notifications'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Sidebar(
            selectedIndex: selectedIndex,
            userName: userName,
            portalSubtitle: portalSubtitle,
            roleLabel: roleLabel,
            destinations: destinations,
            onDestinationSelected: onDestinationSelected,
            onLogout: onLogout,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopHeader(title: title),
                Expanded(
                  child: ColoredBox(
                    color: AppTheme.surface,
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.selectedIndex,
    required this.userName,
    required this.portalSubtitle,
    required this.roleLabel,
    required this.destinations,
    required this.onDestinationSelected,
    required this.onLogout,
  });

  final int selectedIndex;
  final String userName;
  final String portalSubtitle;
  final String roleLabel;
  final List<ShellNavItem> destinations;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppTheme.sidebarWidth,
      decoration: const BoxDecoration(
        color: AppTheme.sidebarBackground,
        border: Border(
          right: BorderSide(color: AppTheme.sidebarBorder),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SidebarBrand(
            userName: userName,
            portalSubtitle: portalSubtitle,
            roleLabel: roleLabel,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: destinations.length,
              itemBuilder: (context, index) {
                final item = destinations[index];
                return _SidebarNavItem(
                  item: item,
                  selected: selectedIndex == index,
                  onTap: () => onDestinationSelected(index),
                );
              },
            ),
          ),
          const Divider(color: AppTheme.sidebarBorder, height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
            child: _SidebarNavItem(
              item: const ShellNavItem(icon: Icons.logout_rounded, label: 'Logout'),
              selected: false,
              isLogout: true,
              onTap: onLogout,
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarBrand extends StatelessWidget {
  const _SidebarBrand({
    required this.userName,
    required this.portalSubtitle,
    required this.roleLabel,
  });

  final String userName;
  final String portalSubtitle;
  final String roleLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppTheme.sidebarBorder),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: AppTheme.brandGradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'SmartBooking',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      portalSubtitle,
                      style: const TextStyle(
                        color: AppTheme.sidebarTextMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.sidebarBorder.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.sidebarBorder),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    gradient: AppTheme.brandGradient,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _initials(userName),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        roleLabel,
                        style: TextStyle(
                          color: AppTheme.sidebarTextMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) {
      return 'A';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class _SidebarNavItem extends StatelessWidget {
  const _SidebarNavItem({
    required this.item,
    required this.selected,
    required this.onTap,
    this.isLogout = false,
  });

  final ShellNavItem item;
  final bool selected;
  final bool isLogout;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = isLogout
        ? const Color(0xFFFCA5A5)
        : selected
            ? Colors.white
            : AppTheme.sidebarText;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: selected && !isLogout
                  ? AppTheme.sidebarSelected
                  : Colors.transparent,
              border: selected && !isLogout
                  ? Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.35))
                  : null,
            ),
            child: Row(
              children: [
                if (selected && !isLogout)
                  Container(
                    width: 3,
                    height: 44,
                    margin: const EdgeInsets.only(left: 4),
                    decoration: BoxDecoration(
                      gradient: AppTheme.brandGradient,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  )
                else
                  const SizedBox(width: 7),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    child: Row(
                      children: [
                        Icon(item.icon, color: foreground, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item.label,
                            style: TextStyle(
                              color: foreground,
                              fontWeight: selected && !isLogout
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopHeader extends StatelessWidget {
  const _TopHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.pagePadding,
        vertical: 22,
      ),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        border: const Border(
          bottom: BorderSide(color: AppTheme.borderLight),
        ),
        boxShadow: AppTheme.headerShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontSize: 26,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'SmartBooking repair service management',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textHint,
                        fontSize: 13,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ShellNavItem {
  const ShellNavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}
