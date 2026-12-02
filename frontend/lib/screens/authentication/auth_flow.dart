import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../providers/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class AuthFlow extends StatelessWidget {
  const AuthFlow({super.key});

  @override
  Widget build(BuildContext context) {
    return Navigator(
      initialRoute: '/',
      onGenerateRoute: (settings) {
        final page = switch (settings.name) {
          '/login' => const LoginScreen(),
          '/register' => const RegisterScreen(),
          '/forgot' => const ForgotPasswordScreen(),
          _ => const WelcomeScreen(),
        };
        return PageRouteBuilder(
          settings: settings,
          transitionDuration: const Duration(milliseconds: 280),
          pageBuilder: (_, _, _) => page,
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxHeight < 700;
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        24,
                        compact ? 16 : 28,
                        24,
                        compact ? 16 : 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              GlowLogo(size: compact ? 72 : 84),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Glow Diet',
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'NOURISH  ·  MOVE  ·  GROW',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: GlowColors.goldDeep,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.8,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: compact ? 20 : 28),
                          Text(
                            'Healthy habits, made for real life.',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Gentle nutrition, home workouts, and progress that fits hostel kitchens, class schedules, and long workdays.',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          SizedBox(height: compact ? 16 : 22),
                          GlowCard(
                            color: GlowColors.blush,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.favorite_outline,
                                  color: GlowColors.clay,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Plans stay personal. We focus on steady progress, not unrealistic weight goals, and never replace care from a clinician.',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: GlowColors.ink),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: compact ? 16 : 22),
                          Row(
                            children: [
                              _WelcomeFeature(
                                icon: Icons.restaurant_menu_outlined,
                                label: 'Simple meals',
                              ),
                              _WelcomeFeature(
                                icon: Icons.fitness_center_outlined,
                                label: 'Quick movement',
                              ),
                              _WelcomeFeature(
                                icon: Icons.trending_up_rounded,
                                label: 'Steady progress',
                              ),
                            ],
                          ),
                          SizedBox(
                            height: compact
                                ? 20
                                : (constraints.maxHeight * 0.11)
                                      .clamp(44.0, 96.0)
                                      .toDouble(),
                          ),
                          GlowButton(
                            label: 'Get started',
                            onPressed: () =>
                                Navigator.pushNamed(context, '/register'),
                          ),
                          const SizedBox(height: 12),
                          GlowButton(
                            label: 'I already have an account',
                            outlined: true,
                            onPressed: () =>
                                Navigator.pushNamed(context, '/login'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WelcomeFeature extends StatelessWidget {
  const _WelcomeFeature({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: GlowColors.goldDeep, size: 24),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: GlowColors.brown,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hide = true;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await context.read<Session>().login(
        email: _email.text.trim(),
        password: _password.text,
      );
    } on ApiException catch (error) {
      if (mounted) showGlowMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Welcome back')),
      body: SafeArea(
        child: GlowContent(
          maxWidth: 560,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              Text(
                'Sign in to the meals, workouts, and progress saved to your account.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 22),
              Form(
                key: _form,
                child: Column(
                  children: [
                    GlowField(
                      controller: _email,
                      label: 'Email',
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) => value != null && value.contains('@')
                          ? null
                          : 'Enter a valid email.',
                    ),
                    const SizedBox(height: 16),
                    GlowField(
                      controller: _password,
                      label: 'Password',
                      obscure: _hide,
                      suffix: IconButton(
                        onPressed: () => setState(() => _hide = !_hide),
                        icon: Icon(
                          _hide
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                      validator: (value) => value == null || value.length < 8
                          ? 'Enter your password.'
                          : null,
                    ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/forgot'),
                  child: const Text('Forgot password?'),
                ),
              ),
              const SizedBox(height: 8),
              GlowButton(
                label: 'Log in',
                loading: _loading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hide = true;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await context.read<Session>().register(
        fullName: _name.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
      );
    } on ApiException catch (error) {
      if (mounted) showGlowMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: GlowContent(
          maxWidth: 560,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              Text(
                'Your password is stored as a hash. Only you can see the health details you add next.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 22),
              Form(
                key: _form,
                child: Column(
                  children: [
                    GlowField(
                      controller: _name,
                      label: 'Full name',
                      validator: (value) =>
                          value != null && value.trim().length >= 2
                          ? null
                          : 'Enter your name.',
                    ),
                    const SizedBox(height: 16),
                    GlowField(
                      controller: _email,
                      label: 'Email',
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) =>
                          value != null &&
                              RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                  .hasMatch(value.trim())
                          ? null
                          : 'Enter a valid email.',
                    ),
                    const SizedBox(height: 16),
                    GlowField(
                      controller: _password,
                      label: 'Password',
                      obscure: _hide,
                      hint: '8+ characters, with a letter and a number',
                      suffix: IconButton(
                        onPressed: () => setState(() => _hide = !_hide),
                        icon: Icon(
                          _hide
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.length < 8 ||
                            !RegExp(r'[A-Za-z]').hasMatch(value) ||
                            !RegExp(r'\d').hasMatch(value)) {
                          return 'Use 8+ characters, including a letter and a number.';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              GlowButton(
                label: 'Create account',
                loading: _loading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  String? _note;
  String? _demoCode;
  bool _loading = false;
  bool _hide = true;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _request() async {
    setState(() => _loading = true);
    try {
      final result = await context.read<Session>().api.forgotPassword(
        _email.text.trim(),
      );
      setState(() {
        _note = result.demoNote ?? result.message;
        _demoCode = result.demoCode;
      });
    } on ApiException catch (error) {
      if (mounted) showGlowMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _reset() async {
    setState(() => _loading = true);
    try {
      final message = await context.read<Session>().api.resetPassword(
        email: _email.text.trim(),
        code: _code.text.trim(),
        password: _password.text,
      );
      if (!mounted) return;
      showGlowMessage(context, message);
      Navigator.pop(context);
    } on ApiException catch (error) {
      if (mounted) showGlowMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset password')),
      body: GlowContent(
        maxWidth: 560,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            Text(
              'Email delivery is not connected in this build. In development, a short-lived reset code can be shown here.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 18),
            GlowField(
              controller: _email,
              label: 'Email',
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 14),
            GlowButton(
              label: 'Send reset code',
              loading: _loading,
              onPressed: _request,
            ),
            if (_note != null) ...[
              const SizedBox(height: 16),
              GlowCard(
                color: GlowColors.blush,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_note!, style: Theme.of(context).textTheme.bodyMedium),
                    if (_demoCode != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Demo code: $_demoCode',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GlowField(
                controller: _code,
                label: 'Reset code',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 14),
              GlowField(
                controller: _password,
                label: 'New password',
                obscure: _hide,
                suffix: IconButton(
                  onPressed: () => setState(() => _hide = !_hide),
                  icon: Icon(
                    _hide
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              GlowButton(
                label: 'Update password',
                outlined: true,
                onPressed: _reset,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
