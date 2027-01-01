// dart, flutter, lib/screens/signup_screen.dart
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../../main.dart';
import '../services/api_service.dart';
import '../services/auth_storage.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/app_dialogs.dart';

class SignupScreen extends StatefulWidget {
  final VoidCallback onLogin;

  const SignupScreen({super.key, required this.onLogin});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  bool _showSuccessAnimation = false;

  Future<void> _submit() async {
    final name = _name.text.trim();
    final username = _username.text.trim();
    final email = _email.text.trim();
    if (name.isEmpty ||
        username.isEmpty ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email) ||
        _password.text.length < 8) {
      await showAppErrorDialog(
        context,
        'Enter your name, username, valid email, and a password of at least 8 characters.',
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final token = await ApiService.signup(name: name, username: username, email: email, password: _password.text);
      await AuthStorage.writeToken(token);
      if (!mounted) return;
      setState(() {
        _loading = false;
        _showSuccessAnimation = true;
      });
      await Future.delayed(const Duration(milliseconds: 1850));
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const RootShell()),
        (_) => false,
      );
    } catch (error) {
      ApiService.clearToken();
      if (mounted) await showAppErrorDialog(context, error.toString());
    } finally {
      if (mounted && !_showSuccessAnimation) {
        setState(() => _loading = false);
      }
    }
  }

  void _unavailable(String feature) {
    showAppUnavailableDialog(
      context,
      '$feature is not wired up to the connected backend yet.',
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.earnColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 30),
                        const SizedBox(height: 12),
                        Text(
                          'Create account',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 29, fontWeight: FontWeight.w800, color: colors.textPrimary, letterSpacing: -0.6),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Sign up to get started',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w400, color: colors.textSecondary),
                        ),
                        const SizedBox(height: 38),
                        authField(
                          controller: _name,
                          hint: 'Full name',
                          icon: Icons.person_outline_rounded,
                          keyboardType: TextInputType.name,
                          autofillHints: const [AutofillHints.name],
                        ),
                        const SizedBox(height: 14),
                        authField(
                          controller: _username,
                          hint: 'Username',
                          prefixWidget: Text('@', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: colors.textPrimary)),
                          autofillHints: const [AutofillHints.username],
                        ),
                        const SizedBox(height: 14),
                        authField(
                          controller: _email,
                          hint: 'Email',
                          icon: Icons.mail_outline_rounded,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                        ),
                        const SizedBox(height: 14),
                        authField(
                          controller: _password,
                          hint: 'Password',
                          icon: Icons.lock_outline_rounded,
                          obscure: _obscure,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.newPassword],
                          onSubmitted: (_) {
                            if (!_loading) _submit();
                          },
                          suffix: GestureDetector(
                            onTap: () => setState(() => _obscure = !_obscure),
                            child: Icon(
                              _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              color: colors.textSecondary,
                              size: 22,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        authGradientButton(
                          label: 'Sign up',
                          loading: _loading,
                          onTap: _loading ? null : _submit,
                        ),
                        const SizedBox(height: 26),
                        authOrDivider(colors, 'Or sign up with'),
                        const SizedBox(height: 24),
                        authSocialButton(
                          colors: colors,
                          icon: const GoogleMark(),
                          label: 'Continue with Google',
                          onTap: () => _unavailable('Google sign-up'),
                        ),
                        const SizedBox(height: 14),
                        authSocialButton(
                          colors: colors,
                          icon: const FacebookMark(),
                          label: 'Continue with Facebook',
                          onTap: () => _unavailable('Facebook sign-up'),
                        ),
                        const SizedBox(height: 28),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Already have an account? ', style: TextStyle(fontSize: 14, color: colors.textPrimary)),
                            GestureDetector(
                              onTap: _loading ? null : widget.onLogin,
                              child: Text(
                                'Log in',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.primary),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_showSuccessAnimation)
          Positioned.fill(
            child: ColoredBox(
              color: (isDark ? const Color(0xFF0E0E10) : Colors.white)
                  .withOpacity(0.96),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 220,
                      height: 220,
                      child: Lottie.asset(
                        'assets/lottie/success_tick.json',
                        fit: BoxFit.contain,
                        repeat: false,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Account created!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Welcome to EarnTube',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
