import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/home/profile_security_drawer.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/external_links.dart';
import 'a11y_helpers.dart';

class AdaptiveScaffold extends StatefulWidget {
  const AdaptiveScaffold({
    super.key,
    required this.currentLocation,
    required this.child,
  });

  final String currentLocation;
  final Widget child;

  static const double desktopBreakpoint = 840;

  @override
  State<AdaptiveScaffold> createState() => _AdaptiveScaffoldState();
}

class _AdaptiveScaffoldState extends State<AdaptiveScaffold> {
  final FocusNode _mainContentFocusNode = FocusNode(
    debugLabel: 'MainContentFocus',
  );
  bool _skipFocused = false;

  @override
  void dispose() {
    _mainContentFocusNode.dispose();
    super.dispose();
  }

  int _selectedIndex() {
    if (widget.currentLocation.startsWith('/projects')) return 1;
    if (widget.currentLocation.startsWith('/checkins')) return 2;
    if (widget.currentLocation.startsWith('/artifacts')) return 3;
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

  void _jumpToMainContent() {
    _mainContentFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final selectedIdx = _selectedIndex();
    final pageTitle = _pageTitle(selectedIdx);
    final activeProject = state.activeProject;
    final loggedHours = activeProject != null
        ? state.totalHoursForProject(activeProject.id)
        : 0.0;
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;

    return Title(
      title: '$pageTitle — TSP Workspace',
      color: AppColors.primary,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= AdaptiveScaffold.desktopBreakpoint;
          final effectiveWidth = constraints.maxWidth / textScale;
          final isCompactHeader = effectiveWidth < 760;
          final showHeaderProjectPill =
              activeProject != null && effectiveWidth >= 1360;

          final projectPill = activeProject == null
              ? null
              : Semantics(
                  button: true,
                  label:
                      'Open active project ${activeProject.title}, ${loggedHours.toStringAsFixed(1)} of ${activeProject.targetHours.toStringAsFixed(0)} hours logged',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => context.go('/projects/${activeProject.id}'),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: 48,
                        maxWidth:
                            showHeaderProjectPill ? 320 : double.infinity,
                      ),
                      child: ExcludeSemantics(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.lightSurface,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.lightText,
                              width: 1.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.folder_open_rounded,
                                size: 15,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  activeProject.title,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.lightText,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.brandBlue.withAlpha(55),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '${loggedHours.toStringAsFixed(1)}/${activeProject.targetHours.toStringAsFixed(0)} hrs',
                                  style: const TextStyle(
                                    color: AppColors.lightText,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );

          return Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              toolbarHeight: textScale > 1.3 ? 68 : 60,
              titleSpacing: 16,
              title: FocusTraversalGroup(
                child: Row(
                  children: [
                    // Focusable skip-to-content button (keeps >=48dp semantic target while taking 4px until focused)
                    Semantics(
                      button: true,
                      label: 'Skip to main content',
                      child: Focus(
                        onFocusChange: (focused) {
                          if (_skipFocused != focused) {
                            setState(() => _skipFocused = focused);
                          }
                        },
                        child: SizedBox(
                          width: _skipFocused ? 168 : 4,
                          height: 48,
                          child: OverflowBox(
                            alignment: Alignment.centerLeft,
                            minWidth: 164,
                            maxWidth: 180,
                            minHeight: 48,
                            maxHeight: 48,
                            child: Opacity(
                              opacity: _skipFocused ? 1 : 0,
                              child: FilledButton(
                                onPressed: _jumpToMainContent,
                                child: const Text('Skip to content'),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const TspBrandMark(fontSize: 16),
                    const SizedBox(width: 10),
                    Flexible(
                      child: TspHeading(
                        pageTitle,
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
                      Flexible(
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
                          child: const Text(
                            'Sample High School Preview',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.lightText,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                if (state.isDemoMode)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await state.signOut();
                      },
                      icon: const ExcludeSemantics(
                        child: Icon(Icons.logout, size: 15),
                      ),
                      label: Text(isCompactHeader ? 'Exit' : 'Exit Preview'),
                    ),
                  ),
                if (!isCompactHeader)
                  Semantics(
                    link: true,
                    hint: 'Opens in new window',
                    child: TextButton.icon(
                      onPressed: () => TspUrls.openExternal(TspUrls.home),
                      icon: const ExcludeSemantics(
                        child: Icon(Icons.open_in_new, size: 15),
                      ),
                      label: const Text('teenserviceproject.org'),
                    ),
                  ),
                if (!isWide)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Semantics(
                      button: true,
                      label:
                          'Open profile and security settings for ${state.currentUser.fullName}',
                      child: Tooltip(
                        message: 'Profile & Security',
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => ProfileSecurityDrawer.show(context),
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: Center(
                              child: ExcludeSemantics(
                                child: CircleAvatar(
                                  radius: 17,
                                  backgroundColor:
                                      AppColors.brandBlue.withAlpha(65),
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
                  FocusTraversalGroup(
                    child: NavigationRail(
                      selectedIndex: selectedIdx,
                      onDestinationSelected: (i) => _onNavigate(context, i),
                      labelType: NavigationRailLabelType.all,
                      leading: const SizedBox(height: 8),
                      trailing: Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Semantics(
                              button: true,
                              label:
                                  'Open profile and security settings for ${state.currentUser.fullName}',
                              child: IconButton(
                                tooltip: 'Profile & Security Settings',
                                onPressed: () =>
                                    ProfileSecurityDrawer.show(context),
                                icon: const Icon(
                                  Icons.manage_accounts_outlined,
                                ),
                              ),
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
                  ),
                  const VerticalDivider(width: 1, color: AppColors.lightText),
                ],
                Expanded(
                  child: FocusTraversalGroup(
                    child: Focus(
                      focusNode: _mainContentFocusNode,
                      child: Column(
                        children: [
                          if (!showHeaderProjectPill && projectPill != null)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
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
                                  constraints:
                                      const BoxConstraints(maxWidth: 1080),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: projectPill,
                                  ),
                                ),
                              ),
                            ),
                          Expanded(child: widget.child),
                        ],
                      ),
                    ),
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
      ),
    );
  }
}
