import 'package:material_ui/material_ui.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';

class FundoraRegisterScreen extends StatefulWidget {
  const FundoraRegisterScreen({
    super.key,
    required this.onRegisterSuccess,
    required this.onBackToLogin,
    this.apiService,
  });

  final ValueChanged<AuthUser> onRegisterSuccess;
  final VoidCallback onBackToLogin;
  final ApiService? apiService;

  @override
  State<FundoraRegisterScreen> createState() => _FundoraRegisterScreenState();
}

class _FundoraRegisterScreenState extends State<FundoraRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _communityNameController = TextEditingController();
  final _cityController = TextEditingController();

  late final ApiService _apiService;
  bool _ownsApi = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _acceptedTerms = false;
  bool _termsError = false;
  bool _isSubmitting = false;
  String _selectedRole = 'member';
  String? _errorMessage;

  static final RegExp _nameRegex = RegExp(r"^[a-zA-Z\s.'-]{2,}$");
  static final RegExp _emailRegex =
      RegExp(r'^[\w.+-]+@([\w-]+\.)+[\w-]{2,}$');
  static final RegExp _indianPhoneRegex = RegExp(r'^[6-9]\d{9}$');
  static final RegExp _upperRegex = RegExp(r'[A-Z]');
  static final RegExp _lowerRegex = RegExp(r'[a-z]');
  static final RegExp _digitRegex = RegExp(r'\d');
  static final RegExp _specialRegex = RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]');

  @override
  void initState() {
    super.initState();
    if (widget.apiService != null) {
      _apiService = widget.apiService!;
    } else {
      _apiService = ApiService();
      _ownsApi = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _communityNameController.dispose();
    _cityController.dispose();
    if (_ownsApi) {
      _apiService.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _errorMessage = null;
      _termsError = !_acceptedTerms;
    });

    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid || !_acceptedTerms) {
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final user = await _apiService.register(
        fullName: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        password: _passwordController.text,
        communityName: _communityNameController.text,
        communityRole: _selectedRole,
        city: _cityController.text,
      );
      if (mounted) {
        widget.onRegisterSuccess(user);
      }
    } catch (ex) {
      if (mounted) {
        final raw = ex.toString().replaceFirst('Exception: ', '');
        setState(() {
          _errorMessage = raw.contains('SocketException') ||
                  raw.contains('ClientException') ||
                  raw.contains('Connection refused')
              ? 'Unable to reach C++ backend at ${_apiService.baseUrl}. Start fundora_backend.exe and try again.'
              : raw;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FundoraColors.warmIvory,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 880;
            final formCard = _buildFormCard(compact: !isWide);

            if (!isWide) {
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: formCard,
                  ),
                ),
              );
            }

            return Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Container(
                    padding: const EdgeInsets.all(44),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          FundoraColors.royalPurple,
                          Color(0xFF4C2E82),
                          FundoraColors.deepPurple,
                        ],
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.asset(
                                'assets/icons/fundora_app_icon.png',
                                width: 48,
                                height: 48,
                                semanticLabel: 'FUNDORA icon',
                              ),
                            ),
                            const SizedBox(width: 14),
                            const Text(
                              'FUNDORA',
                              style: TextStyle(
                                color: FundoraColors.warmIvory,
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.8,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Start your community finance circle.',
                          style: TextStyle(
                            color: FundoraColors.warmIvory,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Create an account with your Indian mobile number and community details to launch funds, contribute, and track expenses transparently.',
                          style: TextStyle(
                            color: FundoraColors.softLavender,
                            fontSize: 15,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(32),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: formCard,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildFormCard({required bool compact}) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: EdgeInsets.all(compact ? 22 : 30),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (compact) ...[
                Center(
                  child: Image.asset(
                    'assets/images/fundora_logo.png',
                    width: 210,
                    semanticLabel: 'FUNDORA logo',
                  ),
                ),
                const SizedBox(height: 16),
              ],
              const Text(
                'Create Account',
                style: TextStyle(
                  color: FundoraColors.royalPurple,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Join your community with your details below.',
                style: TextStyle(
                  color: FundoraColors.mutedText,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 20),
              const _FormSectionHeader('PERSONAL DETAILS'),
              const SizedBox(height: 10),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  hintText: 'Priya Nair',
                  prefixIcon: Icon(
                    Icons.person_outline,
                    color: FundoraColors.royalPurple,
                  ),
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) {
                    return 'Full name is required';
                  }
                  if (!_nameRegex.hasMatch(text)) {
                    return 'Enter a valid name (letters and spaces only)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  hintText: 'priya@fundora.local',
                  prefixIcon: Icon(
                    Icons.email_outlined,
                    color: FundoraColors.royalPurple,
                  ),
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) {
                    return 'Email address is required';
                  }
                  if (!_emailRegex.hasMatch(text)) {
                    return 'Enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                maxLength: 10,
                decoration: InputDecoration(
                  labelText: 'Indian Mobile Number',
                  hintText: '9876543210',
                  counterText: '',
                  prefixIcon: Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: const BoxDecoration(
                      border: Border(
                        right: BorderSide(color: FundoraColors.outline),
                      ),
                    ),
                    alignment: Alignment.center,
                    width: 60,
                    child: const Text(
                      '+91',
                      style: TextStyle(
                        color: FundoraColors.royalPurple,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                validator: (value) {
                  final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
                  if (digits.isEmpty) {
                    return 'Indian mobile number is required';
                  }
                  if (!_indianPhoneRegex.hasMatch(digits)) {
                    return 'Enter a valid 10-digit Indian number (starts with 6-9)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Password',
                  hintText: 'Min 8 chars, upper, lower, number, symbol',
                  prefixIcon: const Icon(
                    Icons.lock_outline,
                    color: FundoraColors.royalPurple,
                  ),
                  suffixIcon: IconButton(
                    tooltip: _obscurePassword
                        ? 'Show password'
                        : 'Hide password',
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: FundoraColors.mutedText,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                validator: (value) {
                  final pwd = value ?? '';
                  if (pwd.isEmpty) {
                    return 'Password is required';
                  }
                  if (pwd.length < 8) {
                    return 'Password must be at least 8 characters';
                  }
                  if (!_upperRegex.hasMatch(pwd) ||
                      !_lowerRegex.hasMatch(pwd) ||
                      !_digitRegex.hasMatch(pwd) ||
                      !_specialRegex.hasMatch(pwd)) {
                    return 'Include uppercase, lowercase, number, and symbol';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: _obscureConfirm,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  prefixIcon: const Icon(
                    Icons.lock_reset_outlined,
                    color: FundoraColors.royalPurple,
                  ),
                  suffixIcon: IconButton(
                    tooltip: _obscureConfirm
                        ? 'Show confirm password'
                        : 'Hide confirm password',
                    icon: Icon(
                      _obscureConfirm
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: FundoraColors.mutedText,
                    ),
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please confirm your password';
                  }
                  if (value != _passwordController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              const _FormSectionHeader('COMMUNITY DETAILS'),
              const SizedBox(height: 10),
              TextFormField(
                controller: _communityNameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Community Name',
                  hintText: 'Green Meadows Welfare Circle',
                  prefixIcon: Icon(
                    Icons.groups_outlined,
                    color: FundoraColors.royalPurple,
                  ),
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) {
                    return 'Community name is required';
                  }
                  if (text.length < 3) {
                    return 'Community name must be at least 3 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedRole,
                decoration: const InputDecoration(
                  labelText: 'Community Role',
                  prefixIcon: Icon(
                    Icons.badge_outlined,
                    color: FundoraColors.royalPurple,
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'member', child: Text('Member')),
                  DropdownMenuItem(
                      value: 'organizer', child: Text('Organizer')),
                  DropdownMenuItem(
                      value: 'treasurer', child: Text('Treasurer')),
                  DropdownMenuItem(
                      value: 'contributor', child: Text('Contributor')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedRole = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cityController,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  labelText: 'City / Region',
                  hintText: 'Coimbatore',
                  prefixIcon: Icon(
                    Icons.location_on_outlined,
                    color: FundoraColors.royalPurple,
                  ),
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) {
                    return 'City or region is required';
                  }
                  if (text.length < 2) {
                    return 'Enter a valid city or region';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: FundoraColors.royalPurple,
                value: _acceptedTerms,
                onChanged: (value) {
                  setState(() {
                    _acceptedTerms = value ?? false;
                    if (_acceptedTerms) {
                      _termsError = false;
                    }
                  });
                },
                title: const Text(
                  'I agree to the community guidelines and terms of service.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: FundoraColors.mutedText,
                  ),
                ),
              ),
              if (_termsError)
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Please accept the terms to continue.',
                    style: TextStyle(
                      color: Color(0xFFB3261E),
                      fontSize: 12,
                    ),
                  ),
                ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: FundoraColors.softCoral,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: FundoraColors.deepPurple,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              FilledButton(
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Create Account',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'Already have an account?',
                    style: TextStyle(
                      color: FundoraColors.mutedText,
                      fontSize: 13,
                    ),
                  ),
                  TextButton(
                    onPressed: widget.onBackToLogin,
                    child: const Text(
                      'Sign In',
                      style: TextStyle(
                        color: FundoraColors.royalPurple,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormSectionHeader extends StatelessWidget {
  const _FormSectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: FundoraColors.royalPurple,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
      ),
    );
  }
}
