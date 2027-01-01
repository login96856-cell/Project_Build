// dart, flutter, lib/screens/login_screen.dart
import 'package:flutter/material.dart';
import '../../../main.dart';
import '../services/api_service.dart';
import '../services/auth_storage.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/app_dialogs.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _pageController = PageController();
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  void _showSignup() {
    _pageController.animateToPage(1, duration: const Duration(milliseconds: 280), curve: Curves.easeInOut);
  }

  void _showLogin() {
    _pageController.animateToPage(0, duration: const Duration(milliseconds: 280), curve: Curves.easeInOut);
  }

  Future<void> _submit() async {
    final identifier = _identifier.text.trim();
    final isEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(identifier);
    final isUsername = RegExp(r'^[A-Za-z0-9_.]{3,30}$').hasMatch(identifier);
    if ((!isEmail && !isUsername) || _password.text.isEmpty) {
      await showAppErrorDialog(
        context,
        'Enter a valid email or username and password.',
      );
      return;
    }
    setState(() => _loading = true);
    try {
      if ((identifier.toLowerCase() == 'demouser@email.com' ||
              identifier.toLowerCase() == 'demouser') &&
          _password.text == 'demouser12345') {
        await AuthStorage.writeDemoMode();
        ApiService.clearToken();
        ApiService.isDemoMode = true;
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const RootShell()),
          (_) => false,
        );
        return;
      }
      final token = await ApiService.login(identifier, _password.text);
      await AuthStorage.writeToken(token);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const RootShell()),
        (_) => false,
      );
    } catch (error) {
      ApiService.clearToken();
      if (mounted) await showAppErrorDialog(context, error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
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
    _pageController.dispose();
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: PageView(
          controller: _pageController,
          children: [
            _buildLoginPage(context),
            SignupScreen(onLogin: _showLogin),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginPage(BuildContext context) {
    final colors = context.earnColors;
    return LayoutBuilder(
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
                      'Welcome back',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 29, fontWeight: FontWeight.w800, color: colors.textPrimary, letterSpacing: -0.6),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Sign in to continue',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w400, color: colors.textSecondary),
                    ),
                    const SizedBox(height: 42),
                    authField(
                      controller: _identifier,
                      hint: 'Email or username',
                      icon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.text,
                      autofillHints: const [AutofillHints.username, AutofillHints.email],
                    ),
                    const SizedBox(height: 14),
                    authField(
                      controller: _password,
                      hint: 'Password',
                      icon: Icons.lock_outline_rounded,
                      obscure: _obscure,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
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
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () => _unavailable('Password reset'),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                          child: Text(
                            'Forgot password?',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.primary),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    authGradientButton(
                      label: 'Log in',
                      loading: _loading,
                      onTap: _loading ? null : _submit,
                    ),
                    const SizedBox(height: 26),
                    authOrDivider(colors, 'Or log in with'),
                    const SizedBox(height: 24),
                    authSocialButton(
                      colors: colors,
                      icon: const GoogleMark(),
                      label: 'Continue with Google',
                      onTap: () => _unavailable('Google sign-in'),
                    ),
                    const SizedBox(height: 14),
                    authSocialButton(
                      colors: colors,
                      icon: const FacebookMark(),
                      label: 'Continue with Facebook',
                      onTap: () => _unavailable('Facebook sign-in'),
                    ),
                    const SizedBox(height: 28),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Don't have an account? ", style: TextStyle(fontSize: 14, color: colors.textPrimary)),
                        GestureDetector(
                          onTap: _loading ? null : _showSignup,
                          child: Text(
                            'Sign up',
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
    );
  }
}
