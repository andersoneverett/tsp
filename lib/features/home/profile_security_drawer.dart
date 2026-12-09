import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/external_links.dart';
import '../../core/widgets/status_pill.dart';
import '../../core/widgets/tsp_card.dart';
import '../../models/models.dart';

class ProfileSecurityDrawer extends StatefulWidget {
  const ProfileSecurityDrawer({super.key});

  static Future<void> show(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 680) {
      return showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'Profile and Security',
        barrierColor: Colors.black54,
        transitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (dialogContext, _, __) {
          return Align(
            alignment: Alignment.centerRight,
            child: Material(
              color: Theme.of(dialogContext).colorScheme.surface,
              elevation: 16,
              child: const SizedBox(
                width: 440,
                height: double.infinity,
                child: SafeArea(child: ProfileSecurityDrawer()),
              ),
            ),
          );
        },
        transitionBuilder: (context, animation, _, child) {
          final offset = Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          );
          return SlideTransition(position: offset, child: child);
        },
      );
    }

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const SizedBox(
        height: 680,
        child: ProfileSecurityDrawer(),
      ),
    );
  }

  @override
  State<ProfileSecurityDrawer> createState() => _ProfileSecurityDrawerState();
}

class _ProfileSecurityDrawerState extends State<ProfileSecurityDrawer> {
  late TextEditingController _firstNameCtrl;
  late TextEditingController _lastNameCtrl;
  late TextEditingController _pronounsCtrl;
  late TextEditingController _ageCtrl;
  late TextEditingController _transitionYearCtrl;
  late TextEditingController _goalsCtrl;
  late String _serviceTrack;
  bool _initialized = false;

  static const List<String> _demographicOptions = [
    'Prefer to share aggregated age & region only',
    'Full optional demographic profile shared',
    'Opt out of demographic reporting',
  ];
  String _selectedDemographicPref = _demographicOptions.first;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final user = AppStateScope.read(context).currentUser;
      _firstNameCtrl = TextEditingController(text: user.firstName);
      _lastNameCtrl = TextEditingController(text: user.lastName);
      _pronounsCtrl = TextEditingController(text: user.pronouns ?? '');
      _ageCtrl = TextEditingController(
        text: user.age != null ? '${user.age}' : '',
      );
      _transitionYearCtrl =
          TextEditingController(text: user.targetTransitionYear);
      _goalsCtrl = TextEditingController(text: user.careerCollegeGoals);
      _serviceTrack = user.serviceTrack;
      if (_demographicOptions.contains(user.demographicSummary)) {
        _selectedDemographicPref = user.demographicSummary!;
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _pronounsCtrl.dispose();
    _ageCtrl.dispose();
    _transitionYearCtrl.dispose();
    _goalsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final user = state.currentUser;
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 12, 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.brandBlue.withAlpha(46),
                child: Text(
                  user.initials,
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.fullName, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '${user.serviceTrack} • Class/Transition ${user.targetTransitionYear}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Youth Track & Career Goals',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _firstNameCtrl,
                      decoration: const InputDecoration(labelText: 'First name'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _lastNameCtrl,
                      decoration: const InputDecoration(labelText: 'Last name'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: ValueKey(_serviceTrack),
                initialValue: _serviceTrack,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Service track'),
                items: [
                  for (final track in UserProfile.serviceTracks)
                    DropdownMenuItem(value: track, child: Text(track)),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _serviceTrack = v);
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _transitionYearCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Target graduation / transition year',
                        hintText: 'e.g., 2027',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 96,
                    child: TextField(
                      controller: _ageCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Age'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _goalsCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Career & college goals',
                  hintText: 'e.g., Computer Science, Nursing, Skilled Trades...',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _pronounsCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Pronouns',
                        hintText: 'e.g., she/her',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      initialValue: user.email,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Account email',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed: () {
                    state.updateProfile(
                      firstName: _firstNameCtrl.text.trim(),
                      lastName: _lastNameCtrl.text.trim(),
                      pronouns: _pronounsCtrl.text.trim(),
                      age: int.tryParse(_ageCtrl.text.trim()),
                      serviceTrack: _serviceTrack,
                      targetTransitionYear: _transitionYearCtrl.text.trim(),
                      careerCollegeGoals: _goalsCtrl.text.trim(),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Profile & goals saved.')),
                    );
                  },
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Save Profile'),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Shared-Device & Account Security',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              TspCard(
                color: AppColors.civicGold.withAlpha(38),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.laptop_chromebook,
                          size: 20,
                          color: AppColors.lightText,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Shared Chromebook & Offline Drafts',
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Keep offline storage OFF on school, library, or shared devices so your logged reflections are not retained in browser storage.',
                      style: theme.textTheme.bodySmall,
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Save drafts offline on this device'),
                      value: state.offlinePersistenceEnabled,
                      onChanged: (enabled) async {
                        final applied =
                            await state.setOfflinePersistence(enabled);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              applied || !state.isFirebaseConfigured
                                  ? (enabled
                                      ? 'Offline drafts enabled on this device.'
                                      : 'Offline drafts disabled and cleared on this device.')
                                  : 'Preference saved. Sign out and refresh for browser offline storage changes to take effect.',
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TspCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.lock_outline, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Password & Account Recovery',
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Signed in with email/password? Send a password reset link anytime, or manage 2-step security in your Google Account.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await state.sendPasswordReset(user.email);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Password reset link sent for ${user.email}.',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.lock_reset, size: 18),
                      label: const Text('Send Password Reset Email'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Optional Privacy Demographics',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  StatusPill(
                    status: user.demographicCompleted ? 'completed' : 'draft',
                    labelOverride:
                        user.demographicCompleted ? 'Completed' : 'Optional',
                    compact: true,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TspCard(
                color: AppColors.secondary.withAlpha(16),
                borderColor: AppColors.secondary.withAlpha(65),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Strictly optional and used only in de-identified, aggregated summaries to understand equitable youth access (ages 16–24).',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedDemographicPref,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Reporting preference',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Prefer to share aggregated age & region only',
                          child: Text(
                            'Share aggregated age & neighborhood only',
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'Full optional demographic profile shared',
                          child: Text(
                            'Include optional background & first-gen status',
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'Opt out of demographic reporting',
                          child: Text('Prefer not to disclose'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedDemographicPref = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonalIcon(
                      onPressed: () {
                        state.updateProfile(
                          demographicCompleted: true,
                          demographicSummary: _selectedDemographicPref,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Demographic preference saved.'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.shield_outlined, size: 18),
                      label: const Text('Save Privacy Preference'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  TextButton.icon(
                    onPressed: () => TspUrls.openExternal(TspUrls.privacy),
                    icon: const Icon(Icons.open_in_new, size: 15),
                    label: const Text('Privacy Policy'),
                  ),
                  TextButton.icon(
                    onPressed: () => TspUrls.openExternal(TspUrls.terms),
                    icon: const Icon(Icons.open_in_new, size: 15),
                    label: const Text('Terms of Use'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: BorderSide(color: AppColors.danger.withAlpha(90)),
                ),
                onPressed: () async {
                  Navigator.of(context).pop();
                  await state.signOut();
                },
                icon: const Icon(Icons.logout, size: 18),
                label: const Text('Sign Out / Exit Demo'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
