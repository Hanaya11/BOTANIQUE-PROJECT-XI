import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';

import 'login.dart';
import 'services/api_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  static const _primary = Color(0xFF1D1433);
  static const _text = Color(0xFF222222);
  static const _hint = Color(0xFF8C8C8C);
  static const _border = Color(0xFFE7E7E7);

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _agreeTerms = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _showMessage('Semua data wajib diisi.');
      return;
    }
    if (!email.contains('@')) {
      _showMessage('Format email tidak valid.');
      return;
    }
    if (password.length < 8) {
      _showMessage('Password minimal 8 karakter.');
      return;
    }
    if (password != _confirmPasswordController.text) {
      _showMessage('Konfirmasi password tidak sama.');
      return;
    }
    if (!_agreeTerms) {
      _showMessage('Setujui syarat dan privasi terlebih dahulu.');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await ApiService.instance.register(name, email, password);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registrasi berhasil. Silakan login.')),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: false,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final veryCompact = constraints.maxHeight < 680;
            final compact = constraints.maxHeight < 760;
            final headerHeight = veryCompact
                ? 80.0
                : compact
                ? (constraints.maxHeight * 0.14).clamp(92.0, 110.0).toDouble()
                : (constraints.maxHeight * 0.17).clamp(128.0, 150.0).toDouble();

            return Column(
              children: [
                SizedBox(
                  height: headerHeight,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/img/splashScreen.jpg',
                        fit: BoxFit.cover,
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black26,
                              Colors.transparent,
                              Colors.black38,
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 25,
                        bottom: 27,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'BOTANIQUÉ',
                              style: GoogleFonts.bricolageGrotesque(
                                fontSize: veryCompact ? 22 : 27,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1.5,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.55),
                                    blurRadius: 8,
                                    offset: const Offset(2, 3),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              'Grow with nature.',
                              style: GoogleFonts.poppins(
                                fontSize: veryCompact ? 10 : 12,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.5),
                                    blurRadius: 6,
                                    offset: const Offset(1, 2),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SafeArea(
                    top: false,
                    child: Transform.translate(
                      offset: const Offset(0, -18),
                      child: Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(maxWidth: 500),
                        padding: EdgeInsets.fromLTRB(
                          24,
                          compact ? 12 : 16,
                          24,
                          8,
                        ),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(35),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTabs(context, compact: compact),
                            SizedBox(height: compact ? 8 : 10),
                            Text(
                              'Create Account',
                              style: _textStyle(
                                compact ? 22 : 24,
                                FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "Let's create your account.",
                              style: _textStyle(12, FontWeight.w400, _hint),
                            ),
                            SizedBox(height: compact ? 8 : 12),
                            _buildLabel('Name'),
                            SizedBox(height: compact ? 3 : 5),
                            _buildInput(
                              controller: _nameController,
                              hint: 'Masukkan nama lengkap',
                              icon: Icons.person_outline,
                              compact: compact,
                            ),
                            SizedBox(height: compact ? 5 : 8),
                            _buildLabel('Email'),
                            SizedBox(height: compact ? 3 : 5),
                            _buildInput(
                              controller: _emailController,
                              hint: 'Masukkan email',
                              icon: Icons.mail_outline,
                              keyboardType: TextInputType.emailAddress,
                              compact: compact,
                            ),
                            SizedBox(height: compact ? 5 : 8),
                            _buildLabel('Password'),
                            SizedBox(height: compact ? 3 : 5),
                            _buildInput(
                              controller: _passwordController,
                              hint: 'Masukkan password',
                              icon: Icons.lock_outline,
                              obscure: _obscurePassword,
                              compact: compact,
                              suffix: IconButton(
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 19,
                                  color: _hint,
                                ),
                              ),
                            ),
                            SizedBox(height: compact ? 5 : 8),
                            _buildLabel('Confirm Password'),
                            SizedBox(height: compact ? 3 : 5),
                            _buildInput(
                              controller: _confirmPasswordController,
                              hint: 'Konfirmasi password',
                              icon: Icons.lock_outline,
                              obscure: _obscureConfirmPassword,
                              compact: compact,
                              suffix: IconButton(
                                onPressed: () => setState(
                                  () => _obscureConfirmPassword =
                                      !_obscureConfirmPassword,
                                ),
                                icon: Icon(
                                  _obscureConfirmPassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 19,
                                  color: _hint,
                                ),
                              ),
                            ),
                            SizedBox(height: compact ? 2 : 4),
                            Row(
                              children: [
                                SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: Checkbox(
                                    value: _agreeTerms,
                                    activeColor: _primary,
                                    side: const BorderSide(color: _border),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    onChanged: (value) => setState(
                                      () => _agreeTerms = value ?? false,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    'Agree to Terms & Privacy',
                                    style: _textStyle(12, FontWeight.w500),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: compact ? 4 : 8),
                            _buildPrimaryButton(
                              _isSubmitting ? 'Memproses...' : 'Sign Up',
                              _isSubmitting ? null : _register,
                              compact: compact,
                            ),
                            if (!veryCompact) ...[
                              SizedBox(height: compact ? 5 : 10),
                              _buildDivider(compact: compact),
                              SizedBox(height: compact ? 5 : 10),
                              _buildSocialButtons(compact: compact),
                              SizedBox(height: compact ? 5 : 10),
                              _buildAuthLink(
                                context,
                                prefix: 'Already have an account?',
                                action: 'Log In',
                                onTap: () => Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const LoginPage(),
                                  ),
                                ),
                                compact: compact,
                              ),
                            ],
                          ],
                        ),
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

  Widget _buildTabs(BuildContext context, {required bool compact}) {
    final tabHeight = compact ? 42.0 : 48.0;
    return Container(
      height: tabHeight,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        border: Border.all(color: _border, width: 1.5),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              ),
              child: Center(
                child: Text(
                  'Log In',
                  style: _textStyle(compact ? 12 : 14, FontWeight.w700),
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _primary,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                'Sign Up',
                style: _textStyle(
                  compact ? 12 : 14,
                  FontWeight.w700,
                  Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // LABEL
  Widget _buildLabel(String text) {
    return Text(text, style: _textStyle(13, FontWeight.w700));
  }

  // INPUT
  Widget _buildInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
    TextInputType? keyboardType,
    bool compact = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: _textStyle(13, FontWeight.w500),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: _textStyle(12, FontWeight.w400, _hint),
        prefixIcon: Icon(icon, size: 19, color: _hint),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: compact ? 10 : 12,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: _border, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: _primary, width: 1.8),
        ),
      ),
    );
  }

  // PRIMARY BUTTON
  Widget _buildPrimaryButton(
    String text,
    VoidCallback? onPressed, {
    required bool compact,
  }) {
    return SizedBox(
      width: double.infinity,
      height: compact ? 44 : 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: _primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: Text(text, style: _textStyle(15, FontWeight.w700, Colors.white)),
      ),
    );
  }

  Widget _buildDivider({required bool compact}) {
    return Row(
      children: [
        const Expanded(child: Divider(color: _border)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'or continue with',
            style: _textStyle(compact ? 10 : 11, FontWeight.w500, _hint),
          ),
        ),
        const Expanded(child: Divider(color: _border)),
      ],
    );
  }

  Widget _buildSocialButtons({required bool compact}) {
    return Row(
      children: [
        Expanded(
          child: _buildSocialButton(
            'G',
            'Google',
            () => _showMessage('Login sosial belum dikonfigurasi.'),
            compact: compact,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSocialButton(
            '●',
            'Apple',
            () => _showMessage('Login sosial belum dikonfigurasi.'),
            compact: compact,
          ),
        ),
      ],
    );
  }

  Widget _buildSocialButton(
    String icon,
    String text,
    VoidCallback onPressed, {
    required bool compact,
  }) {
    return SizedBox(
      height: compact ? 38 : 42,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          side: const BorderSide(color: _border, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              icon,
              style: TextStyle(
                color: _text,
                fontSize: compact ? 14 : 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Text(text, style: _textStyle(compact ? 11 : 13, FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildAuthLink(
    BuildContext context, {
    required String prefix,
    required String action,
    required VoidCallback onTap,
    required bool compact,
  }) {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            '$prefix ',
            style: _textStyle(compact ? 10 : 12, FontWeight.w400),
          ),
          GestureDetector(
            onTap: onTap,
            child: Text(
              action,
              style: _textStyle(
                compact ? 10 : 12,
                FontWeight.w700,
                _primary,
              ).copyWith(decoration: TextDecoration.underline),
            ),
          ),
        ],
      ),
    );
  }

  // TEXT STYLE
  TextStyle _textStyle(double size, FontWeight weight, [Color? color]) {
    return GoogleFonts.poppins(
      fontSize: size,
      fontWeight: weight,
      color: color ?? _text,
    );
  }
}
