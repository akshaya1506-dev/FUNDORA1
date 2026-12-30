import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum FundoraNavSection {
  dashboard,
  community,
  funds,
  contributions,
  expenses,
  analytics,
  reports,
  notifications,
  settings,
  profile,
}

class FundoraNavMeta {
  const FundoraNavMeta({
    required this.section,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badgeCount = 0,
  });

  final FundoraNavSection section;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int badgeCount;
}

const List<FundoraNavMeta> kPrimaryNavItems = [
  FundoraNavMeta(
    section: FundoraNavSection.dashboard,
    label: 'Dashboard',
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard,
  ),
  FundoraNavMeta(
    section: FundoraNavSection.community,
    label: 'Community',
    icon: Icons.groups_outlined,
    selectedIcon: Icons.groups,
  ),
  FundoraNavMeta(
    section: FundoraNavSection.funds,
    label: 'Funds',
    icon: Icons.account_balance_wallet_outlined,
    selectedIcon: Icons.account_balance_wallet,
  ),
  FundoraNavMeta(
    section: FundoraNavSection.contributions,
    label: 'Contributions',
    icon: Icons.volunteer_activism_outlined,
    selectedIcon: Icons.volunteer_activism,
  ),
  FundoraNavMeta(
    section: FundoraNavSection.expenses,
    label: 'Expenses',
    icon: Icons.receipt_long_outlined,
    selectedIcon: Icons.receipt_long,
  ),
];

const List<FundoraNavMeta> kInsightNavItems = [
  FundoraNavMeta(
    section: FundoraNavSection.analytics,
    label: 'Analytics',
    icon: Icons.analytics_outlined,
    selectedIcon: Icons.analytics,
  ),
  FundoraNavMeta(
    section: FundoraNavSection.reports,
    label: 'Reports',
    icon: Icons.summarize_outlined,
    selectedIcon: Icons.summarize,
  ),
  FundoraNavMeta(
    section: FundoraNavSection.notifications,
    label: 'Notifications',
    icon: Icons.notifications_outlined,
    selectedIcon: Icons.notifications,
    badgeCount: 3,
  ),
  FundoraNavMeta(
    section: FundoraNavSection.settings,
    label: 'Settings',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
  ),
];

const FundoraNavMeta kProfileNavItem = FundoraNavMeta(
  section: FundoraNavSection.profile,
  label: 'Profile',
  icon: Icons.person_outline,
  selectedIcon: Icons.person,
);

/// Clean, minimalist collapsible left sidebar inspired by modern app shells,
/// styled with the FUNDORA Royal Purple / Lavender / Coral / Warm Ivory palette.
class FundoraSidebar extends StatelessWidget {
  const FundoraSidebar({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.onLogout,
    this.collapsed = false,
    this.onToggleCollapse,
    this.isDrawer = false,
  });

  final FundoraNavSection selected;
  final ValueChanged<FundoraNavSection> onSelect;
  final VoidCallback onLogout;
  final bool collapsed;
  final VoidCallback? onToggleCollapse;
  final bool isDrawer;

  @override
  Widget build(BuildContext context) {
    final width = isDrawer ? 280.0 : (collapsed ? 76.0 : 256.0);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      width: width,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(color: FundoraColors.outline),
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top header: brand mark + sidebar collapse toggle
            Padding(
              padding: EdgeInsets.fromLTRB(
                collapsed && !isDrawer ? 12 : 16,
                14,
                collapsed && !isDrawer ? 12 : 12,
                10,
              ),
              child: collapsed && !isDrawer
                  ? Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            'assets/icons/fundora_app_icon.png',
                            width: 36,
                            height: 36,
                            semanticLabel: 'FUNDORA icon',
                          ),
                        ),
                        if (onToggleCollapse != null) ...[
                          const SizedBox(height: 8),
                          IconButton(
                            tooltip: 'Expand sidebar',
                            onPressed: onToggleCollapse,
                            icon: const Icon(
                              Icons.view_sidebar_outlined,
                              color: FundoraColors.royalPurple,
                              size: 20,
                            ),
                          ),
                        ],
                      ],
                    )
                  : Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: Image.asset(
                            'assets/icons/fundora_app_icon.png',
                            width: 30,
                            height: 30,
                            semanticLabel: 'FUNDORA icon',
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'FUNDORA',
                            style: TextStyle(
                              color: FundoraColors.royalPurple,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                              letterSpacing: 1.2,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (onToggleCollapse != null)
                          IconButton(
                            tooltip: isDrawer
                                ? 'Close navigation'
                                : 'Collapse sidebar',
                            onPressed: onToggleCollapse,
                            icon: const Icon(
                              Icons.view_sidebar_outlined,
                              color: FundoraColors.mutedText,
                              size: 20,
                            ),
                          ),
                      ],
                    ),
            ),
            const Divider(height: 1, color: FundoraColors.outline),
            // Scrollable navigation sections
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: collapsed && !isDrawer ? 10 : 12,
                  vertical: 12,
                ),
                children: [
                  if (!collapsed || isDrawer)
                    const _SectionLabel('WORKSPACE'),
                  for (final item in kPrimaryNavItems)
                    _SidebarTile(
                      item: item,
                      selected: selected == item.section,
                      collapsed: collapsed && !isDrawer,
                      onTap: () => onSelect(item.section),
                    ),
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: FundoraColors.outline),
                  const SizedBox(height: 12),
                  if (!collapsed || isDrawer)
                    const _SectionLabel('INSIGHTS & ADMIN'),
                  for (final item in kInsightNavItems)
                    _SidebarTile(
                      item: item,
                      selected: selected == item.section,
                      collapsed: collapsed && !isDrawer,
                      onTap: () => onSelect(item.section),
                    ),
                ],
              ),
            ),
            // Pinned footer: Profile & Logout
            const Divider(height: 1, color: FundoraColors.outline),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: collapsed && !isDrawer ? 10 : 12,
                vertical: 10,
              ),
              child: Column(
                children: [
                  _SidebarTile(
                    item: kProfileNavItem,
                    selected: selected == FundoraNavSection.profile,
                    collapsed: collapsed && !isDrawer,
                    onTap: () => onSelect(FundoraNavSection.profile),
                    leadingOverride: CircleAvatar(
                      radius: 13,
                      backgroundColor: selected == FundoraNavSection.profile
                          ? FundoraColors.royalPurple
                          : FundoraColors.softLavender,
                      child: Text(
                        'A',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: selected == FundoraNavSection.profile
                              ? FundoraColors.warmIvory
                              : FundoraColors.royalPurple,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  _LogoutTile(
                    collapsed: collapsed && !isDrawer,
                    onTap: onLogout,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
      child: Text(
        text,
        style: const TextStyle(
          color: FundoraColors.mutedText,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.item,
    required this.selected,
    required this.collapsed,
    required this.onTap,
    this.leadingOverride,
  });

  final FundoraNavMeta item;
  final bool selected;
  final bool collapsed;
  final VoidCallback onTap;
  final Widget? leadingOverride;

  @override
  Widget build(BuildContext context) {
    final bgColor =
        selected ? FundoraColors.softLavender : Colors.transparent;
    final fgColor =
        selected ? FundoraColors.royalPurple : FundoraColors.ink;
    final iconColor =
        selected ? FundoraColors.royalPurple : FundoraColors.mutedText;

    final tile = Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        hoverColor: FundoraColors.softLavender.withValues(alpha: 0.55),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: collapsed ? 0 : 12,
            vertical: 10,
          ),
          child: collapsed
              ? Center(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      leadingOverride ??
                          Icon(
                            selected ? item.selectedIcon : item.icon,
                            color: iconColor,
                            size: 21,
                          ),
                      if (item.badgeCount > 0)
                        Positioned(
                          right: -4,
                          top: -4,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: FundoraColors.coral,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                )
              : Row(
                  children: [
                    leadingOverride ??
                        Icon(
                          selected ? item.selectedIcon : item.icon,
                          color: iconColor,
                          size: 20,
                        ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.label,
                        style: TextStyle(
                          color: fgColor,
                          fontSize: 13.5,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (item.badgeCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: FundoraColors.coral,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${item.badgeCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );

    if (collapsed) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Tooltip(
          message: item.label,
          child: tile,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: tile,
    );
  }
}

class _LogoutTile extends StatelessWidget {
  const _LogoutTile({
    required this.collapsed,
    required this.onTap,
  });

  final bool collapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tile = Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        hoverColor: FundoraColors.softCoral,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: collapsed ? 0 : 12,
            vertical: 10,
          ),
          child: collapsed
              ? const Center(
                  child: Icon(
                    Icons.logout_rounded,
                    color: FundoraColors.coral,
                    size: 20,
                  ),
                )
              : const Row(
                  children: [
                    Icon(
                      Icons.logout_rounded,
                      color: FundoraColors.coral,
                      size: 20,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Logout',
                        style: TextStyle(
                          color: FundoraColors.coral,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );

    return collapsed ? Tooltip(message: 'Logout', child: tile) : tile;
  }
}
