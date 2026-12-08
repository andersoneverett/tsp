import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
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
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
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
  late TextEditingController _phoneCtrl;
  bool _initialized = false;
  String _selectedCohortGroup = 'Prefer to share aggregated age & region only';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final user = AppStateScope.read(context).currentUser;
      _firstNameCtrl = TextEditingController(text: user.firstName);
      _lastNameCtrl = TextEditingController(text: user.lastName);
      _pronounsCtrl = TextEditingController(text: user.pronouns ?? '');
      _phoneCtrl = TextEditingController(text: user.phone ?? '');
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _pronounsCtrl.dispose();
    _phoneCtrl.dispose();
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
                backgroundColor: theme.colorScheme.primary.withAlpha(32),
                child: Text(
                  user.initials,
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${user.role.displayLabel} • ${user.cohort ?? "TSP Cohort"}',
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
              Text('Contact & Pronouns', style: theme.textTheme.titleMedium),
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
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _pronounsCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Pronouns',
                        hintText: 'e.g., they/them',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _phoneCtrl,
                      decoration: const InputDecoration(labelText: 'Mobile phone'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: user.email,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Account email',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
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
                      phone: _phoneCtrl.text.trim(),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Profile details saved.')),
                    );
                  },
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Save Contact Info'),
                ),
              ),
              const SizedBox(height: 24),
              Text('Account Security & MFA', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              TspCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.verified_user_outlined, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Two-Factor Authentication (MFA)',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        StatusPill(
                          status: user.mfaEnabled ? 'approved' : 'pending',
                          labelOverride:
                              user.mfaEnabled ? 'MFA Active' : 'Recommended',
                          compact: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Protect your time logs, reflections, and personal pathway docs with SMS or Authenticator verification via Firebase Auth.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Enable MFA verification'),
                      value: user.mfaEnabled,
                      onChanged: (enabled) {
                        state.updateProfile(mfaEnabled: enabled);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              enabled
                                  ? 'Two-Factor Authentication enabled.'
                                  : 'MFA paused for this account.',
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 16),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await state.sendPasswordReset(user.email);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Password reset link prepared for ${user.email}.',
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
                      'Optional Cohort Demographics',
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
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.privacy_tip_outlined,
                          color: AppColors.secondary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Privacy Promise: Demographic fields are strictly optional and used only in de-identified, aggregated grant reports to expand equitable access for youth ages 16–24. Partner sites never see individual demographic answers.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCohortGroup,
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
                          setState(() => _selectedCohortGroup = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonalIcon(
                      onPressed: () {
                        state.updateProfile(
                          demographicCompleted: true,
                          demographicSummary: _selectedCohortGroup,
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
              const SizedBox(height: 24),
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
                label: const Text('Sign Out / Switch Demo Account'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
