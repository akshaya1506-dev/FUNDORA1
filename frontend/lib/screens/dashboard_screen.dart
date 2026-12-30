import 'package:material_ui/material_ui.dart';

import '../models/campaign.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_layout.dart';

const List<Campaign> _sampleCampaigns = [
  Campaign(
    id: 1,
    ownerId: 1,
    title: 'Clean Water Initiative',
    description: 'Portable filtration kits for rural schools.',
    goalAmountCents: 500000,
    raisedAmountCents: 175000,
    currency: 'USD',
    status: 'active',
    createdAt: '2026-12-30',
  ),
  Campaign(
    id: 2,
    ownerId: 2,
    title: 'Community Coding Lab',
    description: 'Refurbished laptops and weekend workshops.',
    goalAmountCents: 300000,
    raisedAmountCents: 300000,
    currency: 'USD',
    status: 'funded',
    createdAt: '2026-12-30',
  ),
  Campaign(
    id: 3,
    ownerId: 3,
    title: 'Solar Study Lamps',
    description: 'Rechargeable lamps for off-grid students.',
    goalAmountCents: 200000,
    raisedAmountCents: 45000,
    currency: 'USD',
    status: 'active',
    createdAt: '2026-12-30',
  ),
];

class _NavItem {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const List<_NavItem> _navItems = [
  _NavItem(
    label: 'Overview',
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard,
  ),
  _NavItem(
    label: 'Campaigns',
    icon: Icons.volunteer_activism_outlined,
    selectedIcon: Icons.volunteer_activism,
  ),
  _NavItem(
    label: 'Activity',
    icon: Icons.receipt_long_outlined,
    selectedIcon: Icons.receipt_long,
  ),
  _NavItem(
    label: 'Settings',
    icon: Icons.tune_outlined,
    selectedIcon: Icons.tune,
  ),
];

class FundoraDashboardScreen extends StatefulWidget {
  const FundoraDashboardScreen({super.key});

  @override
  State<FundoraDashboardScreen> createState() => _FundoraDashboardScreenState();
}

class _FundoraDashboardScreenState extends State<FundoraDashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: (ctx) => _buildMobileShell(),
      tablet: (ctx) => _buildRailShell(extended: false),
      desktop: (ctx) => _buildRailShell(extended: true),
    );
  }

  Widget _buildMobileShell() {
    return Scaffold(
      backgroundColor: FundoraColors.warmIvory,
      appBar: AppBar(
        title: const Text(
          'FUNDORA',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 14),
            child: Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: _buildContent(columns: 1, padding: 16),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        backgroundColor: Colors.white,
        indicatorColor: FundoraColors.softLavender,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: _navItems
            .map(
              (item) => NavigationDestination(
                icon: Icon(item.icon, color: FundoraColors.mutedText),
                selectedIcon:
                    Icon(item.selectedIcon, color: FundoraColors.royalPurple),
                label: item.label,
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildRailShell({required bool extended}) {
    return Scaffold(
      backgroundColor: FundoraColors.warmIvory,
      appBar: AppBar(
        title: const Text(
          'FUNDORA',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Chip(
              backgroundColor: FundoraColors.lavender.withValues(alpha: 0.25),
              side: BorderSide.none,
              label: Text(
                extended ? 'Desktop View' : 'Tablet View',
                style: const TextStyle(
                  color: FundoraColors.warmIvory,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          NavigationRail(
            extended: extended,
            minExtendedWidth: 210,
            selectedIndex: _selectedIndex,
            backgroundColor: Colors.white,
            indicatorColor: FundoraColors.softLavender,
            selectedIconTheme:
                const IconThemeData(color: FundoraColors.royalPurple),
            selectedLabelTextStyle: const TextStyle(
              color: FundoraColors.royalPurple,
              fontWeight: FontWeight.w700,
            ),
            unselectedIconTheme:
                const IconThemeData(color: FundoraColors.mutedText),
            unselectedLabelTextStyle: const TextStyle(
              color: FundoraColors.mutedText,
            ),
            leading: extended
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Image.asset(
                      'assets/images/fundora_logo.png',
                      width: 168,
                      semanticLabel: 'FUNDORA logo',
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/icons/fundora_app_icon.png',
                        width: 40,
                        height: 40,
                        semanticLabel: 'FUNDORA icon',
                      ),
                    ),
                  ),
            onDestinationSelected: (index) =>
                setState(() => _selectedIndex = index),
            destinations: _navItems
                .map(
                  (item) => NavigationRailDestination(
                    icon: Icon(item.icon),
                    selectedIcon: Icon(item.selectedIcon),
                    label: Text(item.label),
                  ),
                )
                .toList(),
          ),
          const VerticalDivider(width: 1, color: FundoraColors.outline),
          Expanded(
            child: _buildContent(
              columns: extended ? 3 : 2,
              padding: extended ? 28 : 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent({required int columns, required double padding}) {
    return switch (_selectedIndex) {
      0 => _OverviewTab(columns: columns, padding: padding),
      1 => _CampaignsTab(columns: columns, padding: padding),
      2 => _ActivityTab(padding: padding),
      _ => _SettingsTab(padding: padding),
    };
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.columns, required this.padding});

  final int columns;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero welcome banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  FundoraColors.royalPurple,
                  Color(0xFF4D2F82),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Chip(
                  backgroundColor: FundoraColors.lavender,
                  side: BorderSide.none,
                  label: Text(
                    'Community Finance',
                    style: TextStyle(
                      color: FundoraColors.deepPurple,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Fund ideas that lift your community.',
                  style: textTheme.headlineSmall?.copyWith(
                    color: FundoraColors.warmIvory,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Connected to the C++20 + SQLite3 backend at http://127.0.0.1:8080.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: FundoraColors.softLavender,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.add_circle_outline, size: 18),
                      label: const Text('Start Campaign'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        foregroundColor: FundoraColors.warmIvory,
                        side: const BorderSide(color: FundoraColors.lavender),
                      ),
                      icon: const Icon(Icons.sync, size: 18),
                      label: const Text('Sync Backend'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Responsive KPI strip
          _ResponsiveGrid(
            columns: columns,
            spacing: 12,
            children: const [
              _KpiCard(
                label: 'Total Raised',
                value: '\$5,200',
                icon: Icons.savings_outlined,
                accent: FundoraColors.coral,
              ),
              _KpiCard(
                label: 'Active Campaigns',
                value: '3',
                icon: Icons.campaign_outlined,
                accent: FundoraColors.lavender,
              ),
              _KpiCard(
                label: 'Funded Goals',
                value: '1',
                icon: Icons.verified_outlined,
                accent: FundoraColors.royalPurple,
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            'Featured Campaigns',
            style: textTheme.titleMedium?.copyWith(
              color: FundoraColors.royalPurple,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          _ResponsiveGrid(
            columns: columns,
            spacing: 14,
            children:
                _sampleCampaigns.map((c) => _CampaignCard(campaign: c)).toList(),
          ),
        ],
      ),
    );
  }
}

class _CampaignsTab extends StatelessWidget {
  const _CampaignsTab({required this.columns, required this.padding});

  final int columns;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Community Campaigns',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: FundoraColors.royalPurple,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),
          _ResponsiveGrid(
            columns: columns,
            spacing: 14,
            children:
                _sampleCampaigns.map((c) => _CampaignCard(campaign: c)).toList(),
          ),
        ],
      ),
    );
  }
}

class _ActivityTab extends StatelessWidget {
  const _ActivityTab({required this.padding});

  final double padding;

  @override
  Widget build(BuildContext context) {
    const entries = [
      ('Maya Lin', 'Clean Water Initiative', '+\$1,000'),
      ('Noah Brooks', 'Clean Water Initiative', '+\$750'),
      ('Aarav Mehta', 'Community Coding Lab', '+\$3,000'),
      ('Maya Lin', 'Solar Study Lamps', '+\$450'),
    ];

    return ListView.separated(
      padding: EdgeInsets.all(padding),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final (name, campaign, amount) = entries[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: FundoraColors.softLavender,
              child: Text(
                name.substring(0, 1),
                style: const TextStyle(
                  color: FundoraColors.royalPurple,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            title: Text(
              name,
              style: const TextStyle(
                color: FundoraColors.royalPurple,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(campaign),
            trailing: Text(
              amount,
              style: const TextStyle(
                color: FundoraColors.coral,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SettingsTab extends StatelessWidget {
  const _SettingsTab({required this.padding});

  final double padding;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(padding),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/fundora_logo.png',
                  width: 240,
                  semanticLabel: 'FUNDORA logo',
                ),
                const SizedBox(height: 16),
                const Text(
                  'Backend API',
                  style: TextStyle(
                    color: FundoraColors.royalPurple,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                const Text('http://127.0.0.1:8080 (C++20 + SQLite3)'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _ColorSwatch(label: 'Royal Purple', color: FundoraColors.royalPurple),
                _ColorSwatch(label: 'Lavender', color: FundoraColors.lavender),
                _ColorSwatch(label: 'Coral', color: FundoraColors.coral),
                _ColorSwatch(label: 'Warm Ivory', color: FundoraColors.warmIvory),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ResponsiveGrid extends StatelessWidget {
  const _ResponsiveGrid({
    required this.columns,
    required this.spacing,
    required this.children,
  });

  final int columns;
  final double spacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (columns <= 1) {
      return Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: spacing),
            children[i],
          ],
        ],
      );
    }

    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      final rowChildren = <Widget>[];
      for (var j = 0; j < columns; j++) {
        if (j > 0) {
          rowChildren.add(SizedBox(width: spacing));
        }
        final idx = i + j;
        rowChildren.add(
          Expanded(
            child: idx < children.length ? children[idx] : const SizedBox(),
          ),
        );
      }
      if (rows.isNotEmpty) {
        rows.add(SizedBox(height: spacing));
      }
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: rowChildren,
        ),
      );
    }
    return Column(children: rows);
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accent),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      color: FundoraColors.royalPurple,
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                    ),
                  ),
                  Text(
                    label,
                    style: const TextStyle(
                      color: FundoraColors.mutedText,
                      fontSize: 12,
                    ),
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

class _CampaignCard extends StatelessWidget {
  const _CampaignCard({required this.campaign});

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    final progress = (campaign.raisedAmountCents / campaign.goalAmountCents)
        .clamp(0.0, 1.0);
    final isFunded = campaign.status == 'funded';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    campaign.title,
                    style: const TextStyle(
                      color: FundoraColors.royalPurple,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isFunded
                        ? FundoraColors.softCoral
                        : FundoraColors.softLavender,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isFunded ? 'Funded' : 'Active',
                    style: TextStyle(
                      color: isFunded
                          ? FundoraColors.coral
                          : FundoraColors.royalPurple,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              campaign.description,
              style: const TextStyle(
                color: FundoraColors.mutedText,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '\$${(campaign.raisedAmountCents / 100).toStringAsFixed(0)} / \$${(campaign.goalAmountCents / 100).toStringAsFixed(0)}',
              style: const TextStyle(
                color: FundoraColors.royalPurple,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: FundoraColors.outline),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            color: FundoraColors.royalPurple,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
