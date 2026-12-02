import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../core/validators.dart';
import '../../data/services/seed_data.dart';
import '../../providers/auth_provider.dart';
import '../shared/shared.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController =
      TextEditingController(text: SeedData.demoCustomerEmail);
  final _passwordController =
      TextEditingController(text: SeedData.demoPassword);
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _fillDemo(String email, String password) {
    setState(() {
      _emailController.text = email;
      _passwordController.text = password;
    });
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final success = await auth.login(
      _emailController.text,
      _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      if (auth.isAdmin) {
        Navigator.of(context).pushReplacementNamed(Routes.adminDashboard);
      } else {
        Navigator.of(context).pushReplacementNamed(Routes.home);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? 'Login failed'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: const WashNowAppBar(title: 'WashNow Login'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(
                child: WashNowLogo(
                  size: 88,
                  padding: 8,
                  heroTag: 'washnow-logo',
                ),
              ),
              const SizedBox(height: AppSpacing.base),
              const Text(
                'Sign in to WashNow',
                textAlign: TextAlign.center,
                style: AppTextStyles.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              const Text(
                'Book laundry pickups or track your DC Laundry orders',
                textAlign: TextAlign.center,
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: AppSpacing.xl),

              AppCard(
                padding: const EdgeInsets.all(AppSpacing.base),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email Address',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: Validators.email,
                      ),
                      const SizedBox(height: AppSpacing.base),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () {
                              setState(
                                () => _obscurePassword = !_obscurePassword,
                              );
                            },
                          ),
                        ),
                        validator: Validators.password,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      PrimaryButton(
                        label: 'Log In',
                        isLoading: auth.isLoading,
                        onPressed: _handleLogin,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.base),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Don't have an account?",
                    style: AppTextStyles.caption,
                  ),
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context).pushNamed(Routes.register),
                    child: const Text('Register'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Demo Accounts Tile (removed in Phase 6)
              AppCard(
                backgroundColor: AppColors.cobaltTint,
                borderColor: AppColors.cobalt.withAlpha(60),
                padding: EdgeInsets.zero,
                child: ExpansionTile(
                  leading: const Icon(
                    Icons.account_circle_outlined,
                    color: AppColors.cobalt,
                  ),
                  title: const Text(
                    'Demo accounts',
                    style: AppTextStyles.bodyMedium,
                  ),
                  subtitle: const Text(
                    'Tap to autofill for evaluation',
                    style: AppTextStyles.label,
                  ),
                  initiallyExpanded: true,
                  childrenPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.base,
                    vertical: AppSpacing.sm,
                  ),
                  children: [
                    _buildDemoAccountTile(
                      label: 'Maria Santos (Customer with orders)',
                      email: SeedData.demoCustomerEmail,
                      password: SeedData.demoPassword,
                    ),
                    const Divider(height: 1),
                    _buildDemoAccountTile(
                      label: 'Juan Dela Cruz (Empty state demo)',
                      email: SeedData.demoNewUserEmail,
                      password: SeedData.demoPassword,
                    ),
                    const Divider(height: 1),
                    _buildDemoAccountTile(
                      label: 'Admin (Shop Owner / Staff)',
                      email: SeedData.demoAdminEmail,
                      password: SeedData.demoPassword,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDemoAccountTile({
    required String label,
    required String email,
    required String password,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: Text(label, style: AppTextStyles.bodyMedium),
      subtitle: Text('$email • $password', style: AppTextStyles.label),
      trailing: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: () => _fillDemo(email, password),
        child: const Text('Use', style: TextStyle(fontSize: 12)),
      ),
    );
  }
}
