import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/home/profile_security_drawer.dart';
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
        return 'TSP Workspace';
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
    final activeProject = state.activeProject;
    final loggedHours = activeProject != null
        ? state.totalHoursForProject(activeProject.id)
        : 0.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= desktopBreakpoint;
        final isCompactHeader = constraints.maxWidth < 720;
        final showHeaderProjectPill =
            activeProject != null && constraints.maxWidth >= 1360;

        final projectPill = activeProject == null
            ? null
            : InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => context.go('/projects/${activeProject.id}'),
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: showHeaderProjectPill ? 320 : double.infinity,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.lightText, width: 1.8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.folder_open_rounded,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          activeProject.title,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.lightText,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brandBlue.withAlpha(55),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${loggedHours.toStringAsFixed(1)}/${activeProject.targetHours.toStringAsFixed(0)} hrs',
                          style: const TextStyle(
                            color: AppColors.lightText,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );

        return Scaffold(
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
                if (showHeaderProjectPill) ...[
                  const SizedBox(width: 10),
                  Flexible(child: projectPill!),
                ],
                if (state.isDemoMode && !isCompactHeader) ...[
                  const SizedBox(width: 10),
                  Container(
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
                    child: const Text(
                      'Sample High School Preview',
                      style: TextStyle(
                        color: AppColors.lightText,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              if (state.isDemoMode)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await state.signOut();
                    },
                    icon: const Icon(Icons.logout, size: 15),
                    label: Text(isCompactHeader ? 'Exit' : 'Exit Preview'),
                  ),
                ),
              if (!isCompactHeader)
                TextButton.icon(
                  onPressed: () => TspUrls.openExternal(TspUrls.home),
                  icon: const Icon(Icons.open_in_new, size: 15),
                  label: const Text('teenserviceproject.org'),
                ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => ProfileSecurityDrawer.show(context),
                  child: CircleAvatar(
                    radius: 17,
                    backgroundColor: AppColors.brandBlue.withAlpha(65),
                    child: Text(
                      state.currentUser.initials,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.lightText,
                      ),
                    ),
                  ),
                ),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(2.5),
              child: Container(
                height: 2.5,
                color: AppColors.lightText,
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
                          tooltip: 'Profile & High School Track',
                          onPressed: () => ProfileSecurityDrawer.show(context),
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
                const VerticalDivider(width: 1, color: AppColors.lightText),
              ],
              Expanded(
                child: Column(
                  children: [
                    if (!showHeaderProjectPill && projectPill != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: const BoxDecoration(
                          color: AppColors.warmPaper,
                          border: Border(
                            bottom: BorderSide(
                              color: AppColors.lightText,
                              width: 1.5,
                            ),
                          ),
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1080),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: projectPill,
                            ),
                          ),
                        ),
                      ),
                    Expanded(child: child),
                  ],
                ),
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
        );
      },
    );
  }
}
