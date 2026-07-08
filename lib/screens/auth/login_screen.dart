import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  final auth = AuthService();

  bool loading = false;
  bool obscurePassword = true;
  String? error;

  static const Color cordrilaPurple = Color(0xFF6F2DA8);
  static const Color cordrilaAmber = Color(0xFFF8B735);
  static const Color cordrilaTeal = Color(0xFF08AEB0);
  static const Color cordrilaRed = Color(0xFFC93409);
  static const Color cordrilaBlack = Color(0xFF231F20);
  static const Color pageBg = Color(0xFFF8F7F4);
  static const Color cardBorder = Color(0xFFE8E2DA);

  @override
  void initState() {
    super.initState();
    checkAlreadyLoggedIn();
  }

  Future<void> checkAlreadyLoggedIn() async {
    try {
      final user = await auth.getCurrentAppUser();

      if (!mounted) return;

      if (user.isAdmin) {
        context.go('/admin');
      } else {
        context.go('/station/dashboard');
      }
    } catch (_) {
      // No active logged-in user. Stay on login screen.
    }
  }

  Future<void> login() async {
    final enteredEmail = email.text.trim();
    final enteredPassword = password.text.trim();

    if (enteredEmail.isEmpty || enteredPassword.isEmpty) {
      setState(() {
        error = 'Please enter email and password.';
      });
      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final user = await auth.signIn(
        enteredEmail,
        enteredPassword,
      );

      if (!mounted) return;

      if (user.isAdmin) {
        context.go('/admin');
      } else {
        context.go('/station/dashboard');
      }
    } catch (e) {
      setState(() {
        error = cleanError(e);
      });
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  String cleanError(Object e) {
    final message = e.toString().replaceFirst('Exception: ', '');

    if (message.contains('invalid-credential')) {
      return 'Invalid email or password.';
    }

    if (message.contains('user-not-found')) {
      return 'User not found.';
    }

    if (message.contains('wrong-password')) {
      return 'Wrong password.';
    }

    if (message.contains('network-request-failed')) {
      return 'Network error. Please check your internet connection.';
    }

    if (message.contains('api-key-not-valid')) {
      return 'Firebase API key is invalid. Please check firebase_options.dart.';
    }

    return message;
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Widget brandPanel() {
    return Container(
      padding: const EdgeInsets.all(42),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            cordrilaBlack,
            cordrilaPurple,
            cordrilaTeal,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: cordrilaPurple.withOpacity(0.22),
            blurRadius: 34,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -40,
            child: _DecorCircle(
              size: 150,
              color: cordrilaAmber.withOpacity(0.18),
            ),
          ),
          Positioned(
            right: 40,
            bottom: 40,
            child: _DecorCircle(
              size: 82,
              color: cordrilaRed.withOpacity(0.20),
            ),
          ),
          Positioned(
            left: -30,
            bottom: -35,
            child: _DecorCircle(
              size: 120,
              color: cordrilaTeal.withOpacity(0.22),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 96,
                width: 96,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.14),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Image.asset(
                  'assets/images/cordrila_logo.jpeg',
                  fit: BoxFit.contain,
                ),
              ),
              const Spacer(),
              const Text(
                'Cordrila',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 42,
                  height: 1,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Infrastructure Pvt. Ltd.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Operations & Cash Tracker for station-wise expense control, daily entries, and management reporting.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 15,
                  height: 1.5,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const Spacer(),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: const [
                  _FeatureChip(
                    icon: Icons.verified_user,
                    label: 'Secure Login',
                    color: cordrilaPurple,
                  ),
                  _FeatureChip(
                    icon: Icons.receipt_long,
                    label: 'Expense Tracking',
                    color: cordrilaAmber,
                  ),
                  _FeatureChip(
                    icon: Icons.location_city,
                    label: 'Station Reports',
                    color: cordrilaTeal,
                  ),
                  _FeatureChip(
                    icon: Icons.analytics,
                    label: 'Admin Control',
                    color: cordrilaRed,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget loginCard(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 460),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              height: 104,
              width: 104,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: pageBg,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: cardBorder),
              ),
              child: Image.asset(
                'assets/images/cordrila_logo.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Welcome Back',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 27,
              height: 1.15,
              fontWeight: FontWeight.w900,
              color: cordrilaBlack,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Sign in to Cordrila Operations Tracker',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black54,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 30),
          _CordrilaTextField(
            controller: email,
            enabled: !loading,
            label: 'Email address',
            hint: 'Enter your email',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          _CordrilaTextField(
            controller: password,
            enabled: !loading,
            label: 'Password',
            hint: 'Enter your password',
            icon: Icons.lock_outline,
            obscureText: obscurePassword,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              if (!loading) {
                login();
              }
            },
            suffixIcon: IconButton(
              tooltip: obscurePassword ? 'Show password' : 'Hide password',
              onPressed: loading
                  ? null
                  : () {
                      setState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },
              icon: Icon(
                obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cordrilaRed.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: cordrilaRed.withOpacity(0.20),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: cordrilaRed,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      error!,
                      style: const TextStyle(
                        color: cordrilaRed,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            height: 54,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: cordrilaPurple,
                foregroundColor: Colors.white,
                disabledBackgroundColor: cordrilaPurple.withOpacity(0.45),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17),
                ),
                elevation: 0,
              ),
              onPressed: loading ? null : login,
              child: loading
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Colors.white,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.login, size: 20),
                        SizedBox(width: 10),
                        Text(
                          'Login',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _SmallDot(color: cordrilaPurple),
              _SmallDot(color: cordrilaAmber),
              _SmallDot(color: cordrilaTeal),
              _SmallDot(color: cordrilaRed),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Authorized users only',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black38,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: pageBg,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 940;

              if (isWide) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1140),
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 640,
                              child: brandPanel(),
                            ),
                          ),
                          const SizedBox(width: 30),
                          Expanded(
                            child: Center(
                              child: loginCard(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: loginCard(context),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CordrilaTextField extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;
  final String label;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Widget? suffixIcon;
  final ValueChanged<String>? onSubmitted;

  const _CordrilaTextField({
    required this.controller,
    required this.enabled,
    required this.label,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.suffixIcon,
    this.onSubmitted,
  });

  static const Color cordrilaPurple = Color(0xFF6F2DA8);
  static const Color cardBorder = Color(0xFFE8E2DA);

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0xFFFAFAF8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(color: cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(
            color: cordrilaPurple,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _FeatureChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.13),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: Colors.white.withOpacity(0.22),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 8,
            backgroundColor: color,
            child: Icon(
              icon,
              color: Colors.white,
              size: 10,
            ),
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _DecorCircle extends StatelessWidget {
  final double size;
  final Color color;

  const _DecorCircle({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}

class _SmallDot extends StatelessWidget {
  final Color color;

  const _SmallDot({
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
