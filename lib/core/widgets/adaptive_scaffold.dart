import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../features/copilot/copilot_drawer.dart';
import '../../features/home/profile_security_drawer.dart';
import '../../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    required this.currentLocation,
    required this.child,
  });

  final String currentLocation;
  final Widget child;

  static const double desktopBreakpoint = 840;

  int _selectedIndex() {
    if (currentLocation.startsWith('/placements')) return 1;
    if (currentLocation.startsWith('/timelogs')) return 2;
    if (currentLocation.startsWith('/reflections')) return 3;
    if (currentLocation.startsWith('/learning')) return 4;
    return 0;
  }

  String _pageTitle(int index) {
    switch (index) {
      case 1:
        return 'Placements & Positions';
      case 2:
        return 'Time & Activity Logger';
      case 3:
        return 'Monthly Reflections (MSR)';
      case 4:
        return 'E-Learning Hub';
      case 0:
      default:
        return 'TSP Home Hub';
    }
  }

  void _onNavigate(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/home');
      case 1:
        context.go('/placements');
      case 2:
        context.go('/timelogs');
      case 3:
        context.go('/reflections');
      case 4:
        context.go('/learning');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final selectedIdx = _selectedIndex();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= desktopBreakpoint;
        final isCompactHeader = constraints.maxWidth < 680;

        return Stack(
          children: [
            Scaffold(
              appBar: AppBar(
                automaticallyImplyLeading: false,
                titleSpacing: 16,
                title: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.secondary],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Center(
                        child: Text(
                          'T',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        _pageTitle(selectedIdx),
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    if (state.isDemoMode && !isCompactHeader) ...[
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.tertiary.withAlpha(26),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.tertiary.withAlpha(80),
                          ),
                        ),
                        child: const Text(
                          'DEMO MODE',
                          style: TextStyle(
                            color: AppColors.tertiary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                actions: [
                  if (!isCompactHeader)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: SegmentedButton<UserRole>(
                        showSelectedIcon: false,
                        style: const ButtonStyle(
                          visualDensity: VisualDensity.compact,
                        ),
                        segments: const [
                          ButtonSegment(
                            value: UserRole.member,
                            icon: Icon(Icons.person_outline, size: 16),
                            label: Text('Member'),
                          ),
                          ButtonSegment(
                            value: UserRole.supervisor,
                            icon: Icon(Icons.supervisor_account_outlined, size: 16),
                            label: Text('Supervisor'),
                          ),
                        ],
                        selected: {state.activeRole},
                        onSelectionChanged: (values) {
                          if (values.isNotEmpty) {
                            state.switchRole(values.first);
                          }
                        },
                      ),
                    )
                  else
                    PopupMenuButton<UserRole>(
                      tooltip: 'Switch Role View',
                      onSelected: state.switchRole,
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: UserRole.member,
                          child: Text('Member View (16–24)'),
                        ),
                        PopupMenuItem(
                          value: UserRole.supervisor,
                          child: Text('Supervisor View'),
                        ),
                      ],
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Chip(
                          visualDensity: VisualDensity.compact,
                          avatar: Icon(
                            state.isSupervisorView
                                ? Icons.supervisor_account_outlined
                                : Icons.person_outline,
                            size: 16,
                          ),
                          label: Text(
                            state.isSupervisorView ? 'Sup' : 'Member',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: 'Toggle Light/Dark Theme',
                    onPressed: state.toggleThemeMode,
                    icon: Icon(
                      state.themeMode == ThemeMode.dark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                    ),
                  ),
                  if (isWide)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilledButton.tonalIcon(
                        onPressed: state.toggleCopilot,
                        icon: const Icon(Icons.auto_awesome, size: 18),
                        label: Text(
                          state.isCopilotOpen ? 'Hide Copilot' : 'AI Copilot',
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => ProfileSecurityDrawer.show(context),
                      child: CircleAvatar(
                        radius: 17,
                        backgroundColor:
                            theme.colorScheme.primary.withAlpha(30),
                        child: Text(
                          state.currentUser.initials,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(1),
                  child: Divider(height: 1, color: theme.dividerColor),
                ),
              ),
              body: Row(
                children: [
                  if (isWide) ...[
                    NavigationRail(
                      selectedIndex: selectedIdx,
                      onDestinationSelected: (i) => _onNavigate(context, i),
                      labelType: NavigationRailLabelType.all,
                      leading: const SizedBox(height: 8),
                      trailing: Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: IconButton(
                              tooltip: 'Profile & Security Settings',
                              onPressed: () =>
                                  ProfileSecurityDrawer.show(context),
                              icon: const Icon(Icons.manage_accounts_outlined),
                            ),
                          ),
                        ),
                      ),
                      destinations: const [
                        NavigationRailDestination(
                          icon: Icon(Icons.home_outlined),
                          selectedIcon: Icon(Icons.home_rounded),
                          label: Text('Home'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.work_outline),
                          selectedIcon: Icon(Icons.work_rounded),
                          label: Text('Placements'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.schedule_outlined),
                          selectedIcon: Icon(Icons.schedule_rounded),
                          label: Text('Time Logs'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.menu_book_outlined),
                          selectedIcon: Icon(Icons.menu_book_rounded),
                          label: Text('Journal'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.school_outlined),
                          selectedIcon: Icon(Icons.school_rounded),
                          label: Text('Learn'),
                        ),
                      ],
                    ),
                    VerticalDivider(width: 1, color: theme.dividerColor),
                  ],
                  Expanded(child: child),
                  if (isWide && state.isCopilotOpen)
                    SizedBox(
                      width: 390,
                      child: CopilotPanel(onClose: state.closeCopilot),
                    ),
                ],
              ),
              bottomNavigationBar: isWide
                  ? null
                  : NavigationBar(
                      selectedIndex: selectedIdx,
                      onDestinationSelected: (i) => _onNavigate(context, i),
                      destinations: const [
                        NavigationDestination(
                          icon: Icon(Icons.home_outlined),
                          selectedIcon: Icon(Icons.home_rounded),
                          label: 'Home',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.work_outline),
                          selectedIcon: Icon(Icons.work_rounded),
                          label: 'Sites',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.schedule_outlined),
                          selectedIcon: Icon(Icons.schedule_rounded),
                          label: 'Logs',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.menu_book_outlined),
                          selectedIcon: Icon(Icons.menu_book_rounded),
                          label: 'Journal',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.school_outlined),
                          selectedIcon: Icon(Icons.school_rounded),
                          label: 'Learn',
                        ),
                      ],
                    ),
              floatingActionButton: isWide
                  ? null
                  : FloatingActionButton.extended(
                      onPressed: state.toggleCopilot,
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Copilot'),
                    ),
            ),
            if (!isWide && state.isCopilotOpen)
              Positioned.fill(
                child: Material(
                  color: Colors.black54,
                  child: SafeArea(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: 0.88,
                        widthFactor: 1.0,
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(24),
                          ),
                          child: CopilotPanel(
                            onClose: state.closeCopilot,
                            isBottomSheet: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
