import 'package:material_ui/material_ui.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';

class FundoraLoginScreen extends StatefulWidget {
  const FundoraLoginScreen({
    super.key,
    required this.onLoginSuccess,
    this.onNavigateToRegister,
    this.apiService,
  });

  final ValueChanged<AuthUser> onLoginSuccess;
  final VoidCallback? onNavigateToRegister;
  final ApiService? apiService;

  @override
  State<FundoraLoginScreen> createState() => _FundoraLoginScreenState();
}

class _FundoraLoginScreenState extends State<FundoraLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  late final ApiService _apiService;
  bool _ownsApi = false;
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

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
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    if (_ownsApi) {
      _apiService.dispose();
    }
    super.dispose();
  }

  void _fillDemoCredentials() {
    setState(() {
      _emailController.text = 'akshaya@fundora.local';
      _phoneController.text = '9876543210';
      _passwordController.text = 'Fundora@123';
      _errorMessage = null;
    });
  }

  Future<void> _submitLogin() async {
    setState(() => _errorMessage = null);
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isLoading = true);
    try {
      final result = await _apiService.login(
        email: _emailController.text,
        phone: _phoneController.text,
        password: _passwordController.text,
      );
      if (mounted) {
        widget.onLoginSuccess(result.user);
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
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _openForgotPasswordDialog() async {
    final resetController = TextEditingController(
      text: _emailController.text.trim().isNotEmpty
          ? _emailController.text.trim()
          : (_phoneController.text.trim().isNotEmpty
              ? '+91${_phoneController.text.trim()}'
              : ''),
    );
    String? dialogFeedback;
    bool sending = false;
    bool isSuccess = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: FundoraColors.warmIvory,
          title: const Text(
            'Forgot Password',
            style: TextStyle(
              color: FundoraColors.royalPurple,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Column(
            mainAxisSize: .min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter your registered email or +91 mobile number to receive reset instructions.',
                style: TextStyle(
                  color: FundoraColors.mutedText,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: resetController,
                decoration: const InputDecoration(
                  labelText: 'Email or +91 mobile number',
                  prefixIcon: Icon(
                    Icons.mark_email_read_outlined,
                    color: FundoraColors.royalPurple,
                  ),
                ),
              ),
              if (dialogFeedback != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isSuccess
                        ? FundoraColors.softLavender
                        : FundoraColors.softCoral,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    dialogFeedback!,
                    style: TextStyle(
                      color: isSuccess
                          ? FundoraColors.royalPurple
                          : FundoraColors.coral,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
            FilledButton(
              onPressed: sending
                  ? null
                  : () async {
                      final id = resetController.text.trim();
                      if (id.isEmpty) {
                        setDialogState(() {
                          isSuccess = false;
                          dialogFeedback = 'Please enter an email or +91 phone.';
                        });
                        return;
                      }
                      setDialogState(() {
                        sending = true;
                        dialogFeedback = null;
                      });
                      try {
                        final msg =
                            await _apiService.forgotPassword(identifier: id);
                        setDialogState(() {
                          isSuccess = true;
                          dialogFeedback = msg;
                        });
                      } catch (ex) {
                        setDialogState(() {
                          isSuccess = false;
                          dialogFeedback =
                              ex.toString().replaceFirst('Exception: ', '');
                        });
                      } finally {
                        setDialogState(() => sending = false);
                      }
                    },
              child: sending
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Send Reset Link'),
            ),
          ],
        ),
      ),
    );
    resetController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FundoraColors.warmIvory,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 860;
            final formCard = _buildFormCard(compact: !isWide);

            if (!isWide) {
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: formCard,
                  ),
                ),
              );
            }

            return Row(
              children: [
                // Left royal purple brand hero panel
                Expanded(
                  flex: 5,
                  child: Container(
                    padding: const EdgeInsets.all(48),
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: FundoraColors.lavender.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'COMMUNITY FINANCE PLATFORM',
                            style: TextStyle(
                              color: FundoraColors.warmIvory,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.asset(
                                'assets/icons/fundora_app_icon.png',
                                width: 52,
                                height: 52,
                                semanticLabel: 'FUNDORA icon',
                              ),
                            ),
                            const SizedBox(width: 14),
                            const Text(
                              'FUNDORA',
                              style: TextStyle(
                                color: FundoraColors.warmIvory,
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2.0,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Pool funds, track contributions, and grow together with complete transparency.',
                          style: TextStyle(
                            color: FundoraColors.softLavender,
                            fontSize: 17,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 32),
                        const Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            _HeroBadge(
                              icon: Icons.verified_user_outlined,
                              label: 'C++20 Auth API',
                            ),
                            _HeroBadge(
                              icon: Icons.storage_outlined,
                              label: 'SQLite3 Secured',
                            ),
                            _HeroBadge(
                              icon: Icons.phone_android_outlined,
                              label: 'Android & Web',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // Right login form panel
                Expanded(
                  flex: 6,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(40),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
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
        padding: EdgeInsets.all(compact ? 22 : 32),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (compact) ...[
                Center(
                  child: Image.asset(
                    'assets/images/fundora_logo.png',
                    width: 220,
                    semanticLabel: 'FUNDORA logo',
                  ),
                ),
                const SizedBox(height: 18),
              ],
              const Text(
                'Welcome back',
                style: TextStyle(
                  color: FundoraColors.royalPurple,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Sign in with your email, +91 mobile number, and password.',
                style: TextStyle(
                  color: FundoraColors.mutedText,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 22),
              // Email field
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  hintText: 'you@fundora.local',
                  prefixIcon: Icon(
                    Icons.email_outlined,
                    color: FundoraColors.royalPurple,
                  ),
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) {
                    return 'Please enter your email address';
                  }
                  if (!text.contains('@') || !text.contains('.')) {
                    return 'Enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              // +91 Mobile number field
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                maxLength: 10,
                decoration: InputDecoration(
                  labelText: 'Mobile Number',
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
                    return 'Please enter your +91 mobile number';
                  }
                  if (digits.length != 10) {
                    return 'Enter a valid 10-digit Indian mobile number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              // Password field with Show/Hide toggle
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submitLogin(),
                decoration: InputDecoration(
                  labelText: 'Password',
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
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 6),
              // Forgot password row
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _openForgotPasswordDialog,
                  style: TextButton.styleFrom(
                    foregroundColor: FundoraColors.royalPurple,
                  ),
                  child: const Text(
                    'Forgot Password?',
                    style: TextStyle(fontWeight: FontWeight.w600),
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
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: FundoraColors.coral,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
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
                  ),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _isLoading ? null : _submitLogin,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Sign In',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
              const SizedBox(height: 14),
              Center(
                child: TextButton.icon(
                  onPressed: _fillDemoCredentials,
                  icon: const Icon(Icons.auto_fix_high_outlined, size: 16),
                  label: const Text('Use demo account'),
                ),
              ),
              if (widget.onNavigateToRegister != null) ...[
                const SizedBox(height: 4),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'New to FUNDORA?',
                      style: TextStyle(
                        color: FundoraColors.mutedText,
                        fontSize: 13,
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onNavigateToRegister,
                      child: const Text(
                        'Create Account',
                        style: TextStyle(
                          color: FundoraColors.royalPurple,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: FundoraColors.lavender.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: FundoraColors.coral, size: 16),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: FundoraColors.warmIvory,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
