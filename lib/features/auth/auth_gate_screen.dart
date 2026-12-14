import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/external_links.dart';
import '../../core/widgets/a11y_helpers.dart';
import '../../core/widgets/tsp_card.dart';

class AuthGateScreen extends StatefulWidget {
  const AuthGateScreen({super.key});

  @override
  State<AuthGateScreen> createState() => _AuthGateScreenState();
}

class _AuthGateScreenState extends State<AuthGateScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isRegisterMode = false;
  bool _obscurePassword = true;
  String? _validationError;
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
    final valid = _formKey.currentState?.validate() ?? false;
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;
    if (!valid || email.isEmpty || password.isEmpty) {
      setState(() {
        _validationError = 'Please enter a valid email address and password.';
      });
      return;
    }

    setState(() => _validationError = null);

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
    final displayError = _validationError ?? state.authError;

    return Title(
      title: _isRegisterMode
          ? 'Create Student Account — TSP Workspace'
          : 'Sign In — TSP Workspace',
      color: AppColors.primary,
      child: Scaffold(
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
                      child: AutofillGroup(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const TspBrandMark(
                                    fontSize: 18,
                                    horizontalPadding: 12,
                                    verticalPadding: 5,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TspHeading(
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
                                          final ok =
                                              await state.signInWithGoogle();
                                          if (ok && context.mounted) {
                                            context.go('/home');
                                          }
                                        },
                                  icon: const ExcludeSemantics(
                                    child: Icon(Icons.login_rounded, size: 18),
                                  ),
                                  label: const Text('Continue with Google'),
                                ),
                              ),
                              const SizedBox(height: 14),

                              SegmentedButton<bool>(
                                showSelectedIcon: true,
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
                                  setState(() {
                                    _isRegisterMode = v.first;
                                    _validationError = null;
                                  });
                                },
                              ),
                              const SizedBox(height: 14),
                              if (_isRegisterMode) ...[
                                TspResponsivePair(
                                  first: TextFormField(
                                    controller: _firstNameCtrl,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [
                                      AutofillHints.givenName,
                                    ],
                                    decoration: const InputDecoration(
                                      labelText: 'First name',
                                    ),
                                  ),
                                  second: TextFormField(
                                    controller: _lastNameCtrl,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [
                                      AutofillHints.familyName,
                                    ],
                                    decoration: const InputDecoration(
                                      labelText: 'Last name',
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              TextFormField(
                                controller: _emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [
                                  AutofillHints.email,
                                  AutofillHints.username,
                                ],
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                        ? 'Enter your email address'
                                        : null,
                                decoration: const InputDecoration(
                                  labelText: 'Email address',
                                  prefixIcon: Icon(Icons.email_outlined),
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _passwordCtrl,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                autofillHints: _isRegisterMode
                                    ? const [AutofillHints.newPassword]
                                    : const [AutofillHints.password],
                                onFieldSubmitted: (_) {
                                  if (!state.isAuthLoading) {
                                    _submitAuth(state);
                                  }
                                },
                                validator: (v) => (v == null || v.isEmpty)
                                    ? 'Enter your password'
                                    : null,
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    tooltip: _obscurePassword
                                        ? 'Show password'
                                        : 'Hide password',
                                    onPressed: () {
                                      setState(
                                        () => _obscurePassword =
                                            !_obscurePassword,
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
                              if (displayError != null) ...[
                                const SizedBox(height: 12),
                                Semantics(
                                  container: true,
                                  liveRegion: true,
                                  child: Text(
                                    displayError,
                                    style: const TextStyle(
                                      color: AppColors.danger,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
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
                                            semanticsLabel:
                                                'Signing in, please wait',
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
                                  Semantics(
                                    link: true,
                                    hint: 'Opens in new window',
                                    child: TextButton(
                                      onPressed: () =>
                                          TspUrls.openExternal(TspUrls.privacy),
                                      child: const Text('Privacy Policy'),
                                    ),
                                  ),
                                  Semantics(
                                    link: true,
                                    hint: 'Opens in new window',
                                    child: TextButton(
                                      onPressed: () =>
                                          TspUrls.openExternal(TspUrls.terms),
                                      child: const Text('Terms of Use'),
                                    ),
                                  ),
                                  Semantics(
                                    link: true,
                                    hint: 'Opens in new window',
                                    child: TextButton(
                                      onPressed: () =>
                                          TspUrls.openExternal(TspUrls.home),
                                      child:
                                          const Text('teenserviceproject.org'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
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
      ),
    );
  }
}
