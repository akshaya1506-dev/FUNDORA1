import 'package:material_ui/material_ui.dart';

import '../models/campaign.dart';
import '../theme/app_theme.dart';
import '../widgets/fundora_sidebar.dart';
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

class FundoraDashboardScreen extends StatefulWidget {
  const FundoraDashboardScreen({
    super.key,
    this.userName = 'Akshaya',
    this.userEmail = 'akshaya@fundora.local',
    this.onLogoutConfirmed,
  });

  final String userName;
  final String userEmail;
  final VoidCallback? onLogoutConfirmed;

  @override
  State<FundoraDashboardScreen> createState() => _FundoraDashboardScreenState();
}

class _FundoraDashboardScreenState extends State<FundoraDashboardScreen> {
  final GlobalKey<ScaffoldState> _mobileScaffoldKey =
      GlobalKey<ScaffoldState>();

  FundoraNavSection _selected = FundoraNavSection.dashboard;
  bool _desktopCollapsed = false;
  bool _tabletExpanded = false;

  String get _sectionTitle => switch (_selected) {
        FundoraNavSection.dashboard => 'Dashboard',
        FundoraNavSection.community => 'Community',
        FundoraNavSection.funds => 'Funds',
        FundoraNavSection.contributions => 'Contributions',
        FundoraNavSection.expenses => 'Expenses',
        FundoraNavSection.analytics => 'Analytics',
        FundoraNavSection.reports => 'Reports',
        FundoraNavSection.notifications => 'Notifications',
        FundoraNavSection.settings => 'Settings',
        FundoraNavSection.profile => 'Profile',
      };

  void _handleSelect(FundoraNavSection section, {bool fromDrawer = false}) {
    setState(() => _selected = section);
    if (fromDrawer) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleLogout({bool fromDrawer = false}) async {
    if (fromDrawer) {
      Navigator.of(context).pop();
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: FundoraColors.warmIvory,
        title: const Text(
          'Log out of FUNDORA?',
          style: TextStyle(
            color: FundoraColors.royalPurple,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: const Text(
          'You will be signed out of your current community finance session.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Signed out of FUNDORA.'),
          backgroundColor: FundoraColors.royalPurple,
        ),
      );
      if (widget.onLogoutConfirmed != null) {
        widget.onLogoutConfirmed!();
      } else {
        setState(() => _selected = FundoraNavSection.dashboard);
      }
    }
  }

  int get _mobileBottomIndex => switch (_selected) {
        FundoraNavSection.dashboard => 0,
        FundoraNavSection.funds => 1,
        FundoraNavSection.contributions => 2,
        FundoraNavSection.notifications => 3,
        _ => 0,
      };

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: (ctx) => _buildMobileShell(),
      tablet: (ctx) => _buildSidebarShell(
        collapsed: !_tabletExpanded,
        onToggleCollapse: () =>
            setState(() => _tabletExpanded = !_tabletExpanded),
        columns: 2,
        padding: 20,
        badgeLabel: 'Tablet View',
      ),
      desktop: (ctx) => _buildSidebarShell(
        collapsed: _desktopCollapsed,
        onToggleCollapse: () =>
            setState(() => _desktopCollapsed = !_desktopCollapsed),
        columns: 3,
        padding: 28,
        badgeLabel: 'Desktop View',
      ),
    );
  }

  Widget _buildMobileShell() {
    return Scaffold(
      key: _mobileScaffoldKey,
      backgroundColor: FundoraColors.warmIvory,
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: FundoraSidebar(
          selected: _selected,
          isDrawer: true,
          onSelect: (section) => _handleSelect(section, fromDrawer: true),
          onLogout: () => _handleLogout(fromDrawer: true),
          onToggleCollapse: () => Navigator.of(context).pop(),
        ),
      ),
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Open menu',
          icon: const Icon(Icons.menu),
          onPressed: () => _mobileScaffoldKey.currentState?.openDrawer(),
        ),
        title: Text(
          _sectionTitle,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => _handleSelect(FundoraNavSection.notifications),
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: _buildContent(columns: 1, padding: 16),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _mobileBottomIndex,
        backgroundColor: Colors.white,
        indicatorColor: FundoraColors.softLavender,
        onDestinationSelected: (index) {
          final target = switch (index) {
            0 => FundoraNavSection.dashboard,
            1 => FundoraNavSection.funds,
            2 => FundoraNavSection.contributions,
            _ => FundoraNavSection.notifications,
          };
          _handleSelect(target);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined, color: FundoraColors.mutedText),
            selectedIcon:
                Icon(Icons.dashboard, color: FundoraColors.royalPurple),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined,
                color: FundoraColors.mutedText),
            selectedIcon: Icon(Icons.account_balance_wallet,
                color: FundoraColors.royalPurple),
            label: 'Funds',
          ),
          NavigationDestination(
            icon: Icon(Icons.volunteer_activism_outlined,
                color: FundoraColors.mutedText),
            selectedIcon: Icon(Icons.volunteer_activism,
                color: FundoraColors.royalPurple),
            label: 'Contribute',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined,
                color: FundoraColors.mutedText),
            selectedIcon:
                Icon(Icons.notifications, color: FundoraColors.royalPurple),
            label: 'Alerts',
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarShell({
    required bool collapsed,
    required VoidCallback onToggleCollapse,
    required int columns,
    required double padding,
    required String badgeLabel,
  }) {
    return Scaffold(
      backgroundColor: FundoraColors.warmIvory,
      body: Row(
        children: [
          FundoraSidebar(
            selected: _selected,
            collapsed: collapsed,
            onToggleCollapse: onToggleCollapse,
            onSelect: (section) => _handleSelect(section),
            onLogout: () => _handleLogout(),
          ),
          Expanded(
            child: Column(
              children: [
                // Top workspace header bar
                Container(
                  height: 60,
                  padding: EdgeInsets.symmetric(horizontal: padding),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      bottom: BorderSide(color: FundoraColors.outline),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        _sectionTitle,
                        style: const TextStyle(
                          color: FundoraColors.royalPurple,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: FundoraColors.softLavender,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          badgeLabel,
                          style: const TextStyle(
                            color: FundoraColors.royalPurple,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _buildContent(columns: columns, padding: padding),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent({required int columns, required double padding}) {
    return switch (_selected) {
      FundoraNavSection.dashboard =>
        _OverviewTab(columns: columns, padding: padding),
      FundoraNavSection.community =>
        _CommunityTab(columns: columns, padding: padding),
      FundoraNavSection.funds =>
        _FundsTab(columns: columns, padding: padding),
      FundoraNavSection.contributions =>
        _ContributionsTab(padding: padding),
      FundoraNavSection.expenses =>
        _ExpensesTab(padding: padding),
      FundoraNavSection.analytics =>
        _AnalyticsTab(columns: columns, padding: padding),
      FundoraNavSection.reports =>
        _ReportsTab(padding: padding),
      FundoraNavSection.notifications =>
        _NotificationsTab(padding: padding),
      FundoraNavSection.settings =>
        _SettingsTab(padding: padding),
      FundoraNavSection.profile =>
        _ProfileTab(padding: padding, onLogout: () => _handleLogout()),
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
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [FundoraColors.royalPurple, Color(0xFF4D2F82)],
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
                      label: const Text('Start Fund'),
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
                label: 'Active Funds',
                value: '3',
                icon: Icons.account_balance_wallet_outlined,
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
            'Featured Funds',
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

class _CommunityTab extends StatelessWidget {
  const _CommunityTab({required this.columns, required this.padding});

  final int columns;
  final double padding;

  @override
  Widget build(BuildContext context) {
    const members = [
      ('Aarav Mehta', 'Fund Organizer', '12 contributions'),
      ('Maya Lin', 'Top Contributor', '18 contributions'),
      ('Noah Brooks', 'Community Member', '7 contributions'),
    ];

    return SingleChildScrollView(
      padding: EdgeInsets.all(padding),
      child: _ResponsiveGrid(
        columns: columns,
        spacing: 14,
        children: members
            .map(
              (m) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: FundoraColors.softLavender,
                        child: Text(
                          m.$1.substring(0, 1),
                          style: const TextStyle(
                            color: FundoraColors.royalPurple,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.$1,
                              style: const TextStyle(
                                color: FundoraColors.royalPurple,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              m.$2,
                              style: const TextStyle(
                                color: FundoraColors.mutedText,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              m.$3,
                              style: const TextStyle(
                                color: FundoraColors.coral,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _FundsTab extends StatelessWidget {
  const _FundsTab({required this.columns, required this.padding});

  final int columns;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(padding),
      child: _ResponsiveGrid(
        columns: columns,
        spacing: 14,
        children:
            _sampleCampaigns.map((c) => _CampaignCard(campaign: c)).toList(),
      ),
    );
  }
}

class _ContributionsTab extends StatelessWidget {
  const _ContributionsTab({required this.padding});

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

class _ExpensesTab extends StatelessWidget {
  const _ExpensesTab({required this.padding});

  final double padding;

  @override
  Widget build(BuildContext context) {
    const expenses = [
      ('Filtration Units Batch #1', 'Clean Water Initiative', '-\$820'),
      ('Refurbished Laptops (x5)', 'Community Coding Lab', '-\$2,150'),
      ('Solar Lamp Shipping', 'Solar Study Lamps', '-\$190'),
    ];

    return ListView.separated(
      padding: EdgeInsets.all(padding),
      itemCount: expenses.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final (item, fund, cost) = expenses[index];
        return Card(
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: FundoraColors.softCoral,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                color: FundoraColors.coral,
              ),
            ),
            title: Text(
              item,
              style: const TextStyle(
                color: FundoraColors.royalPurple,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(fund),
            trailing: Text(
              cost,
              style: const TextStyle(
                color: FundoraColors.royalPurple,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AnalyticsTab extends StatelessWidget {
  const _AnalyticsTab({required this.columns, required this.padding});

  final int columns;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ResponsiveGrid(
            columns: columns,
            spacing: 12,
            children: const [
              _KpiCard(
                label: 'Avg. Contribution',
                value: '\$1,300',
                icon: Icons.trending_up,
                accent: FundoraColors.coral,
              ),
              _KpiCard(
                label: 'Funding Velocity',
                value: '+24%',
                icon: Icons.speed_outlined,
                accent: FundoraColors.lavender,
              ),
              _KpiCard(
                label: 'Expense Ratio',
                value: '60.7%',
                icon: Icons.pie_chart_outline,
                accent: FundoraColors.royalPurple,
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Goal Completion Progress',
                    style: TextStyle(
                      color: FundoraColors.royalPurple,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 16),
                  _ProgressRow('Clean Water Initiative', 0.35),
                  SizedBox(height: 12),
                  _ProgressRow('Community Coding Lab', 1.0),
                  SizedBox(height: 12),
                  _ProgressRow('Solar Study Lamps', 0.225),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow(this.label, this.value);

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: FundoraColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${(value * 100).round()}%',
              style: const TextStyle(
                color: FundoraColors.coral,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(value: value, minHeight: 8),
        ),
      ],
    );
  }
}

class _ReportsTab extends StatelessWidget {
  const _ReportsTab({required this.padding});

  final double padding;

  @override
  Widget build(BuildContext context) {
    const reports = [
      ('Q4 Community Summary', 'Generated 30 Dec 2026 · PDF / CSV'),
      ('Monthly Expense Ledger', 'Generated 28 Dec 2026 · SQLite Export'),
      ('Contribution Receipts', 'Generated 22 Dec 2026 · 4 records'),
    ];

    return ListView.separated(
      padding: EdgeInsets.all(padding),
      itemCount: reports.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final (title, subtitle) = reports[index];
        return Card(
          child: ListTile(
            leading: const Icon(
              Icons.summarize_outlined,
              color: FundoraColors.royalPurple,
            ),
            title: Text(
              title,
              style: const TextStyle(
                color: FundoraColors.royalPurple,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(subtitle),
            trailing: OutlinedButton(
              onPressed: () {},
              child: const Text('Export'),
            ),
          ),
        );
      },
    );
  }
}

class _NotificationsTab extends StatelessWidget {
  const _NotificationsTab({required this.padding});

  final double padding;

  @override
  Widget build(BuildContext context) {
    const alerts = [
      ('Community Coding Lab reached 100%!', '2h ago', true),
      ('Maya Lin contributed \$1,000 to Clean Water.', '5h ago', true),
      ('New expense receipt awaiting review.', '1d ago', true),
    ];

    return ListView.separated(
      padding: EdgeInsets.all(padding),
      itemCount: alerts.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final (message, time, unread) = alerts[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor:
                  unread ? FundoraColors.softCoral : FundoraColors.softLavender,
              child: Icon(
                Icons.notifications_active_outlined,
                color: unread ? FundoraColors.coral : FundoraColors.royalPurple,
                size: 20,
              ),
            ),
            title: Text(
              message,
              style: const TextStyle(
                color: FundoraColors.royalPurple,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(time),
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
                _ColorSwatch(
                    label: 'Royal Purple', color: FundoraColors.royalPurple),
                _ColorSwatch(label: 'Lavender', color: FundoraColors.lavender),
                _ColorSwatch(label: 'Coral', color: FundoraColors.coral),
                _ColorSwatch(
                    label: 'Warm Ivory', color: FundoraColors.warmIvory),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({required this.padding, required this.onLogout});

  final double padding;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(padding),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: FundoraColors.royalPurple,
                      child: Text(
                        'A',
                        style: TextStyle(
                          color: FundoraColors.warmIvory,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Akshaya',
                            style: TextStyle(
                              color: FundoraColors.royalPurple,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'akshaya@fundora.local · Organizer',
                            style: TextStyle(color: FundoraColors.mutedText),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Divider(color: FundoraColors.outline),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Edit Profile'),
                    ),
                    FilledButton.icon(
                      onPressed: onLogout,
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text('Logout'),
                    ),
                  ],
                ),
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
