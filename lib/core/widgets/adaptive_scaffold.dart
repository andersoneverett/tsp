import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/copilot/copilot_drawer.dart';
import '../../features/home/profile_security_drawer.dart';
import '../../services/seed_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/external_links.dart';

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
    if (currentLocation.startsWith('/projects')) return 1;
    if (currentLocation.startsWith('/checkins')) return 2;
    if (currentLocation.startsWith('/artifacts')) return 3;
    return 0;
  }

  String _pageTitle(int index) {
    switch (index) {
      case 1:
        return 'Scope & Ideate';
      case 2:
        return 'Milestone Check-Ins';
      case 3:
        return 'Career & College Artifacts';
      case 0:
      default:
        return 'TSP Youth Workspace';
    }
  }

  void _onNavigate(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/home');
      case 1:
        context.go('/projects');
      case 2:
        context.go('/checkins');
      case 3:
        context.go('/artifacts');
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
        final isCompactHeader = constraints.maxWidth < 720;

        return Stack(
          children: [
            Scaffold(
              appBar: AppBar(
                automaticallyImplyLeading: false,
                titleSpacing: 16,
                title: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brandBlue,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: AppColors.lightText,
                          width: 2.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.lightText,
                            offset: Offset(3, 3),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: const Text(
                        'tsp',
                        style: TextStyle(
                          fontFamily: 'Carter One',
                          color: AppColors.lightText,
                          fontSize: 16,
                          height: 1.1,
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
                      PopupMenuButton<DemoPersona>(
                        tooltip: 'Switch Demo Persona',
                        onSelected: state.switchDemoPersona,
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: DemoPersona.highSchool,
                            child: Text('17yo High School Service-Learning'),
                          ),
                          PopupMenuItem(
                            value: DemoPersona.bridgeYear,
                            child: Text('19yo Bridge / Gap Year'),
                          ),
                        ],
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.civicGold,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.lightText,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                state.demoPersona == DemoPersona.highSchool
                                    ? 'DEMO: 17yo HS'
                                    : 'DEMO: 19yo Bridge',
                                style: const TextStyle(
                                  color: AppColors.lightText,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 3),
                              const Icon(
                                Icons.arrow_drop_down,
                                size: 16,
                                color: AppColors.lightText,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                actions: [
                  if (!isCompactHeader)
                    TextButton.icon(
                      onPressed: () => TspUrls.openExternal(TspUrls.home),
                      icon: const Icon(Icons.open_in_new, size: 15),
                      label: const Text('teenserviceproject.org'),
                    ),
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
                          state.isCopilotOpen ? 'Hide Generator' : 'AI Generator',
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
                        backgroundColor: AppColors.brandBlue.withAlpha(46),
                        child: Text(
                          state.currentUser.initials,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(2.5),
                  child: Container(
                    height: theme.brightness == Brightness.light ? 2.5 : 1,
                    color: theme.brightness == Brightness.light
                        ? AppColors.lightText
                        : theme.dividerColor,
                  ),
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
                              tooltip: 'Profile, Track & Chromebook Privacy',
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
                          icon: Icon(Icons.lightbulb_outline),
                          selectedIcon: Icon(Icons.lightbulb_rounded),
                          label: Text('Scope'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.fact_check_outlined),
                          selectedIcon: Icon(Icons.fact_check_rounded),
                          label: Text('Check-Ins'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.description_outlined),
                          selectedIcon: Icon(Icons.description_rounded),
                          label: Text('Artifacts'),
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
                          icon: Icon(Icons.lightbulb_outline),
                          selectedIcon: Icon(Icons.lightbulb_rounded),
                          label: 'Scope',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.fact_check_outlined),
                          selectedIcon: Icon(Icons.fact_check_rounded),
                          label: 'Check-Ins',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.description_outlined),
                          selectedIcon: Icon(Icons.description_rounded),
                          label: 'Artifacts',
                        ),
                      ],
                    ),
              floatingActionButton: isWide
                  ? null
                  : FloatingActionButton.extended(
                      onPressed: state.toggleCopilot,
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('AI Drafts'),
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
