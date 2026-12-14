import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../core/validators.dart';
import '../../data/models/app_user.dart';
import '../../data/services/psgc_service.dart';
import '../../providers/auth_provider.dart';
import '../shared/shared.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _streetController = TextEditingController();
  final _landmarkController = TextEditingController();

  List<PSGCItem> _provinces = [];
  List<PSGCItem> _municipalities = [];
  List<PSGCItem> _barangays = [];

  PSGCItem? _selectedProvince;
  PSGCItem? _selectedMunicipality;
  PSGCItem? _selectedBarangay;

  bool _loadingProvinces = true;
  bool _loadingMunicipalities = false;
  bool _loadingBarangays = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _loadProvinces();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _streetController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  Future<void> _loadProvinces() async {
    setState(() => _loadingProvinces = true);
    final list = await PSGCService.getProvinces();
    if (!mounted) return;
    setState(() {
      _provinces = list;
      _loadingProvinces = false;
      final cotabato = list
          .where((p) => p.name.contains('Cotabato'))
          .firstOrNull;
      if (cotabato != null) {
        _onProvinceChanged(cotabato);
      }
    });
  }

  Future<void> _onProvinceChanged(PSGCItem? prov) async {
    if (prov == null) return;
    setState(() {
      _selectedProvince = prov;
      _selectedMunicipality = null;
      _selectedBarangay = null;
      _municipalities = [];
      _barangays = [];
      _loadingMunicipalities = true;
    });

    final list = await PSGCService.getCitiesMunicipalities(prov.code);
    if (!mounted) return;
    setState(() {
      _municipalities = list;
      _loadingMunicipalities = false;
      final tulunan = list
          .where((m) => m.name.toLowerCase() == 'tulunan')
          .firstOrNull;
      if (tulunan != null) {
        _onMunicipalityChanged(tulunan);
      }
    });
  }

  Future<void> _onMunicipalityChanged(PSGCItem? mun) async {
    if (mun == null) return;
    setState(() {
      _selectedMunicipality = mun;
      _selectedBarangay = null;
      _barangays = [];
      _loadingBarangays = true;
    });

    final list = await PSGCService.getBarangays(mun.code);
    if (!mounted) return;
    setState(() {
      _barangays = list;
      _loadingBarangays = false;
      if (list.isNotEmpty) {
        _selectedBarangay = list.first;
      }
    });
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedProvince == null ||
        _selectedMunicipality == null ||
        _selectedBarangay == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select Province, Municipality, and Barangay'),
        ),
      );
      return;
    }

    final defaultAddress = Address(
      id: const Uuid().v4(),
      province: _selectedProvince!.name,
      municipality: _selectedMunicipality!.name,
      barangay: _selectedBarangay!.name,
      street: _streetController.text.trim(),
      landmark: _landmarkController.text.trim(),
    );

    final auth = context.read<AuthProvider>();
    final success = await auth.register(
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      mobile: _mobileController.text,
      email: _emailController.text,
      password: _passwordController.text,
      defaultAddress: defaultAddress,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context)
          .pushNamedAndRemoveUntil(Routes.home, (route) => false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? 'Registration failed'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: const WashNowAppBar(title: 'Create Account'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.zero,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BrandHero(
                  key: const ValueKey('register-hero'),
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    children: [
                      const WashNowLogo(
                        size: 60,
                        padding: 8,
                        borderRadius: AppRadius.control,
                        heroTag: 'washnow-logo',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Join WashNow',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.titleLarge.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Book laundry pickups right to your doorstep in Tulunan.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: Colors.white.withAlpha(222),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.lg,
                    AppSpacing.xl,
                    AppSpacing.xl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SectionHeader(title: 'Personal Information'),
                            const SizedBox(height: AppSpacing.md),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _firstNameController,
                                    decoration: const InputDecoration(
                                      labelText: 'First Name',
                                    ),
                                    validator: (v) =>
                                        Validators.required(v, 'First name'),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: TextFormField(
                                    controller: _lastNameController,
                                    decoration: const InputDecoration(
                                      labelText: 'Last Name',
                                    ),
                                    validator: (v) =>
                                        Validators.required(v, 'Last name'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            TextFormField(
                              controller: _mobileController,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'Mobile Number',
                                hintText: '09XXXXXXXXX',
                                prefixIcon: Icon(Icons.phone_outlined),
                              ),
                              validator: Validators.mobile,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email Address',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                              validator: Validators.email,
                            ),
                            const SizedBox(height: AppSpacing.md),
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
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                ),
                              ),
                              validator: Validators.password,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            TextFormField(
                              controller: _confirmPasswordController,
                              obscureText: _obscureConfirmPassword,
                              decoration: InputDecoration(
                                labelText: 'Confirm Password',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscureConfirmPassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                  onPressed: () => setState(
                                    () => _obscureConfirmPassword =
                                        !_obscureConfirmPassword,
                                  ),
                                ),
                              ),
                              validator: (v) => Validators.confirmPassword(
                                _passwordController.text,
                              )(v),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.base),

                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SectionHeader(
                              title: 'Default Address',
                              subtitle:
                                  'Philippine Standard Geographic Code (PSGC)',
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _loadingProvinces
                                ? const LoadingSkeleton(
                                    height: 48,
                                    borderRadius: AppRadius.control,
                                  )
                                : DropdownButtonFormField<PSGCItem>(
                                    isExpanded: true,
                                    initialValue: _selectedProvince,
                                    decoration: const InputDecoration(
                                      labelText: 'Province',
                                    ),
                                    items: _provinces
                                        .map(
                                          (p) => DropdownMenuItem(
                                            value: p,
                                            child: Text(
                                              p.name,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: _onProvinceChanged,
                                    validator: (v) =>
                                        v == null ? 'Select province' : null,
                                  ),
                            const SizedBox(height: AppSpacing.md),
                            _loadingMunicipalities
                                ? const LoadingSkeleton(
                                    height: 48,
                                    borderRadius: AppRadius.control,
                                  )
                                : DropdownButtonFormField<PSGCItem>(
                                    isExpanded: true,
                                    initialValue: _selectedMunicipality,
                                    decoration: const InputDecoration(
                                      labelText: 'Municipality / City',
                                    ),
                                    items: _municipalities
                                        .map(
                                          (m) => DropdownMenuItem(
                                            value: m,
                                            child: Text(
                                              m.name,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: _onMunicipalityChanged,
                                    validator: (v) => v == null
                                        ? 'Select municipality'
                                        : null,
                                  ),
                            const SizedBox(height: AppSpacing.md),
                            _loadingBarangays
                                ? const LoadingSkeleton(
                                    height: 48,
                                    borderRadius: AppRadius.control,
                                  )
                                : DropdownButtonFormField<PSGCItem>(
                                    isExpanded: true,
                                    initialValue: _selectedBarangay,
                                    decoration: const InputDecoration(
                                      labelText: 'Barangay',
                                    ),
                                    items: _barangays
                                        .map(
                                          (b) => DropdownMenuItem(
                                            value: b,
                                            child: Text(
                                              b.name,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (b) =>
                                        setState(() => _selectedBarangay = b),
                                    validator: (v) =>
                                        v == null ? 'Select barangay' : null,
                                  ),
                            const SizedBox(height: AppSpacing.md),
                            TextFormField(
                              controller: _streetController,
                              decoration: const InputDecoration(
                                labelText: 'Street Name / House No.',
                                hintText: 'e.g. 123 Rizal Street',
                              ),
                              validator: (v) =>
                                  Validators.required(v, 'Street'),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            TextFormField(
                              controller: _landmarkController,
                              decoration: const InputDecoration(
                                labelText: 'Landmark',
                                hintText:
                                    'e.g. Near Municipal Hall or beside church',
                              ),
                              validator: (v) =>
                                  Validators.required(v, 'Landmark'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      PrimaryButton(
                        label: 'Complete Registration',
                        isLoading: auth.isLoading,
                        onPressed: _handleRegister,
                      ),
                      const SizedBox(height: AppSpacing.base),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
