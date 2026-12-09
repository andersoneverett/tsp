import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/external_links.dart';
import '../../core/widgets/tsp_card.dart';
import '../../services/seed_data.dart';

class AuthGateScreen extends StatefulWidget {
  const AuthGateScreen({super.key});

  @override
  State<AuthGateScreen> createState() => _AuthGateScreenState();
}

class _AuthGateScreenState extends State<AuthGateScreen> {
  bool _isRegisterMode = false;
  bool _obscurePassword = true;
  final TextEditingController _firstNameCtrl = TextEditingController();
  final TextEditingController _lastNameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitAuth(AppState state) async {
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your email and password.')),
      );
      return;
    }

    final bool ok;
    if (_isRegisterMode) {
      ok = await state.registerWithEmail(
        firstName: _firstNameCtrl.text.trim().isEmpty
            ? 'TSP'
            : _firstNameCtrl.text.trim(),
        lastName: _lastNameCtrl.text.trim().isEmpty
            ? 'Participant'
            : _lastNameCtrl.text.trim(),
        email: email,
        password: password,
      );
    } else {
      ok = await state.signInWithEmail(email: email, password: password);
    }

    if (ok && mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1020),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 820;

                  final demoHeroCard = TspCard(
                    padding: const EdgeInsets.all(28),
                    color: AppColors.brandBlue.withAlpha(24),
                    borderColor: AppColors.brandBlue.withAlpha(110),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.brandBlue,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppColors.lightText,
                                  width: 2.5,
                                ),
                              ),
                              child: const Text(
                                'tsp',
                                style: TextStyle(
                                  color: AppColors.lightText,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.secondary.withAlpha(28),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                'YOUTH AGES 16–24',
                                style: TextStyle(
                                  color: AppColors.secondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Teen Service Project',
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Turn your service-learning, bridge year, or paid service year into verified outcomes: Scope & Ideate → Milestone Check-Ins → Resume & College Artifacts.',
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 22),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: theme.dividerColor),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.bolt_rounded,
                                    color: AppColors.tertiary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Instant Browser Demo Mode',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Explore two realistic youth tracks immediately with pre-populated Concept Cards, check-ins, and AI-ready career artifacts:',
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  onPressed: () {
                                    state.enterDemoMode(
                                      persona: DemoPersona.highSchool,
                                    );
                                    context.go('/home');
                                  },
                                  icon: const Icon(Icons.school_outlined),
                                  label: const Text(
                                    'Demo: 17yo High School Service-Learning',
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    state.enterDemoMode(
                                      persona: DemoPersona.bridgeYear,
                                    );
                                    context.go('/home');
                                  },
                                  icon: const Icon(Icons.explore_outlined),
                                  label: const Text(
                                    'Demo: 19yo Bridge / Gap Year',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _FeatureTag('Asset Mapping'),
                            _FeatureTag('Design Thinking'),
                            _FeatureTag('Stakeholder Listening'),
                            _FeatureTag('Impact Reflection'),
                            _FeatureTag('Common App & Resume'),
                          ],
                        ),
                      ],
                    ),
                  );

                  final firebaseAuthCard = TspCard(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _isRegisterMode
                                    ? 'Create Youth Account'
                                    : 'Sign In to tsp_platform',
                                style: theme.textTheme.titleLarge,
                              ),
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
                          ],
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: (state.isFirebaseConfigured
                                    ? AppColors.success
                                    : AppColors.info)
                                .withAlpha(22),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                state.isFirebaseConfigured
                                    ? Icons.cloud_done_outlined
                                    : Icons.info_outline,
                                size: 16,
                                color: state.isFirebaseConfigured
                                    ? AppColors.success
                                    : AppColors.info,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  state.isFirebaseConfigured
                                      ? 'Live Firebase Auth ready.'
                                      : 'Placeholder firebase_options.dart active—use Demo Mode or run `flutterfire configure`.',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Shared-device Chromebook persistence safeguard
                        TspCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          color: AppColors.warning.withAlpha(22),
                          borderColor: AppColors.warning.withAlpha(80),
                          borderRadius: 12,
                          child: SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            title: const Text(
                              'Remember reflections offline on this device',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: const Text(
                              'Shared-device warning: Leave OFF on school or library Chromebooks so private reflections are not cached locally.',
                              style: TextStyle(fontSize: 11.5),
                            ),
                            value: state.offlinePersistenceEnabled,
                            onChanged: state.setOfflinePersistence,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Google Sign-In
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: state.isAuthLoading
                                ? null
                                : () async {
                                    final ok = await state.signInWithGoogle();
                                    if (ok && context.mounted) {
                                      context.go('/home');
                                    }
                                  },
                            icon: const Icon(Icons.login_rounded, size: 18),
                            label: const Text('Continue with Google'),
                          ),
                        ),
                        const SizedBox(height: 14),

                        SegmentedButton<bool>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(value: false, label: Text('Email Sign In')),
                            ButtonSegment(
                              value: true,
                              label: Text('Create Account'),
                            ),
                          ],
                          selected: {_isRegisterMode},
                          onSelectionChanged: (v) {
                            setState(() => _isRegisterMode = v.first);
                          },
                        ),
                        const SizedBox(height: 14),
                        if (_isRegisterMode) ...[
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _firstNameCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'First name',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: _lastNameCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Last name',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email address',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _passwordCtrl,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(
                                  () => _obscurePassword = !_obscurePassword,
                                );
                              },
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                        ),
                        if (state.authError != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            state.authError!,
                            style: const TextStyle(
                              color: AppColors.danger,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: state.isAuthLoading
                                ? null
                                : () => _submitAuth(state),
                            child: state.isAuthLoading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    _isRegisterMode
                                        ? 'Create Account with Email'
                                        : 'Sign In with Email',
                                  ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            TextButton(
                              onPressed: () =>
                                  TspUrls.openExternal(TspUrls.privacy),
                              child: const Text('Privacy Policy'),
                            ),
                            TextButton(
                              onPressed: () =>
                                  TspUrls.openExternal(TspUrls.terms),
                              child: const Text('Terms of Use'),
                            ),
                            TextButton(
                              onPressed: () =>
                                  TspUrls.openExternal(TspUrls.home),
                              child: const Text('teenserviceproject.org'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 11, child: demoHeroCard),
                        const SizedBox(width: 24),
                        Expanded(flex: 9, child: firebaseAuthCard),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      demoHeroCard,
                      const SizedBox(height: 20),
                      firebaseAuthCard,
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureTag extends StatelessWidget {
  const _FeatureTag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}
