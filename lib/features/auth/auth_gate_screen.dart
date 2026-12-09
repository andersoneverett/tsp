import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/external_links.dart';
import '../../core/widgets/tsp_card.dart';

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
            ? 'Student'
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
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TspCard(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.brandBlue,
                                borderRadius: BorderRadius.circular(10),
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
                                  fontSize: 18,
                                  height: 1.1,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _isRegisterMode
                                    ? 'Create Student Account'
                                    : 'Sign In to TSP Workspace',
                                style: theme.textTheme.titleLarge,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'High school service-learning workspace: scope community projects, log milestone check-ins, and build college & career artifacts.',
                          style: theme.textTheme.bodySmall,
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
                            ButtonSegment(
                              value: false,
                              label: Text('Email Sign In'),
                            ),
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
                                      color: AppColors.lightText,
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
                          spacing: 8,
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
                  ),
                  const SizedBox(height: 14),
                  TextButton(
                    onPressed: () {
                      state.enterDemoMode();
                      context.go('/home');
                    },
                    child: const Text(
                      'Educator or reviewer? Preview sample high school workspace',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
