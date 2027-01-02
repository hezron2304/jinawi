import 'package:flutter/material.dart' hide Text;
import '../../data/jinawi_storage.dart';
import '../components/image_mappers.dart';
import '../components/localized_text.dart';
import '../localization.dart';
import '../theme/jinawi_theme.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;
  final VoidCallback onOpenRegister;

  const LoginScreen({
    super.key,
    required this.onLoginSuccess,
    required this.onOpenRegister,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _rememberMe = true;
  bool _obscurePassword = true;
  bool _loading = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _prefillSavedEmail();
  }

  Future<void> _prefillSavedEmail() async {
    final auth = await JinawiStorage().loadAuthState();
    if (mounted && auth.emailOrPhone.isNotEmpty) {
      _emailCtrl.text = auth.emailOrPhone;
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitLogin() async {
    final email = _emailCtrl.text.trim();
    final pass = _passwordCtrl.text;
    if (email.isEmpty) {
      setState(() => _errorMsg = tr('Masukkan email atau nomor HP Anda.'));
      return;
    }
    if (pass.length < 4) {
      setState(() => _errorMsg = tr('Password minimal 4 karakter.'));
      return;
    }
    setState(() {
      _loading = true;
      _errorMsg = null;
    });
    final storage = JinawiStorage();
    final saved = await storage.loadAuthState();
    if (saved.savedPasswordHash.isNotEmpty &&
        saved.emailOrPhone.isNotEmpty &&
        saved.emailOrPhone.toLowerCase() == email.toLowerCase() &&
        saved.savedPasswordHash != pass) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMsg = tr('Password tidak cocok. Coba periksa kembali.');
      });
      return;
    }
    await storage.setOnboardingDone(true);
    await storage.setLoggedIn(
      loggedIn: true,
      emailOrPhone: email,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    widget.onLoginSuccess();
  }

  Future<void> _loginWithGoogle() async {
    setState(() {
      _loading = true;
      _errorMsg = null;
    });
    final storage = JinawiStorage();
    await storage.setOnboardingDone(true);
    await storage.setLoggedIn(
      loggedIn: true,
      emailOrPhone: 'pemilik@jinawi.id',
    );
    if (!mounted) return;
    setState(() => _loading = false);
    widget.onLoginSuccess();
  }

  void _showForgotPasswordDialog() {
    final resetCtrl = TextEditingController(text: _emailCtrl.text.trim());
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Reset Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Masukkan email atau nomor HP terdaftar untuk mengirim tautan pemulihan akun.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: resetCtrl,
              decoration: InputDecoration(
                hintText: tr('Email atau Nomor HP'),
                prefixIcon: const Icon(Icons.mail_outline_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    tr('Instruksi pemulihan telah dikirim ke akun Anda.'),
                  ),
                ),
              );
            },
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final topPad = MediaQuery.of(context).padding.top;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFFF4FAF1),
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFF8FCF6),
                    Color(0xFFE7F5E1),
                    Color(0xFFCDEBC3),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -40,
            right: -35,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: JinawiColors.emeraldSoft.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -45,
            left: -40,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                color: JinawiColors.emeraldPrimary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                22,
                topPad > 0 ? 14 : 24,
                22,
                bottomPad + 24,
              ),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  // Brand Logo
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: JinawiColors.emeraldDark,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: JinawiColors.emeraldDark
                              .withValues(alpha: 0.25),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(11),
                    child: Image.asset(JinawiAssets.logo, fit: BoxFit.contain),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Jinawi',
                    style: tt.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: JinawiColors.emeraldDark,
                      fontSize: 30,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Bersama, kita tumbuh lebih maju',
                    style: tt.bodyMedium?.copyWith(
                      color: const Color(0xFF425D4A),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 22),

                  // White Login Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: JinawiColors.emeraldDark
                              .withValues(alpha: 0.10),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Masuk ke Akun Anda',
                          style: tt.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: JinawiColors.emeraldDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Lanjutkan perjalanan bersama Jinawi',
                          style: tt.bodySmall?.copyWith(
                            color: const Color(0xFF667B6C),
                          ),
                        ),
                        const SizedBox(height: 20),

                        _AuthInputField(
                          fieldKey: const Key('login_email_input'),
                          controller: _emailCtrl,
                          hintText: tr('Email atau Nomor HP'),
                          icon: Icons.mail_outline_rounded,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 12),
                        _AuthInputField(
                          fieldKey: const Key('login_password_input'),
                          controller: _passwordCtrl,
                          hintText: tr('Password'),
                          icon: Icons.lock_outline_rounded,
                          obscureText: _obscurePassword,
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 20,
                              color: const Color(0xFF6B7F71),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            InkWell(
                              onTap: () =>
                                  setState(() => _rememberMe = !_rememberMe),
                              borderRadius: BorderRadius.circular(8),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: Checkbox(
                                      value: _rememberMe,
                                      onChanged: (v) => setState(
                                        () => _rememberMe = v ?? true,
                                      ),
                                      activeColor: JinawiColors.emeraldPrimary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Ingat saya',
                                    style: tt.bodySmall?.copyWith(
                                      color: const Color(0xFF3E5245),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: _showForgotPasswordDialog,
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 4,
                                ),
                                minimumSize: Size.zero,
                              ),
                              child: Text(
                                'Lupa password?',
                                style: tt.bodySmall?.copyWith(
                                  color: JinawiColors.emeraldPrimary,
                                  fontWeight: FontWeight.w700,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),

                        if (_errorMsg != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFEDED),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _errorMsg!,
                              style: tt.bodySmall?.copyWith(
                                color: const Color(0xFFB42318),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 16),

                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: FilledButton(
                            key: const Key('login_submit_btn'),
                            onPressed: _loading ? null : _submitLogin,
                            style: FilledButton.styleFrom(
                              backgroundColor: JinawiColors.emeraldPrimary,
                              foregroundColor: Colors.white,
                              shape: const StadiumBorder(),
                            ),
                            child: _loading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Masuk',
                                        style: tt.titleSmall?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        Row(
                          children: [
                            Expanded(
                              child: Divider(
                                color: Colors.grey.shade300,
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                'atau',
                                style: tt.bodySmall?.copyWith(
                                  color: const Color(0xFF7B8E81),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                color: Colors.grey.shade300,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton(
                            key: const Key('login_google_btn'),
                            onPressed: _loading ? null : _loginWithGoogle,
                            style: OutlinedButton.styleFrom(
                              shape: const StadiumBorder(),
                              side: BorderSide(color: Colors.grey.shade300),
                              foregroundColor: const Color(0xFF283A2F),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 22,
                                  height: 22,
                                  alignment: Alignment.center,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xFFF3F6F4),
                                  ),
                                  child: const Text(
                                    'G',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 14,
                                      color: Color(0xFF4285F4),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Masuk dengan Google',
                                  style: tt.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF283A2F),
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
                            Text(
                              'Belum punya akun? ',
                              style: tt.bodySmall?.copyWith(
                                color: const Color(0xFF5D7063),
                              ),
                            ),
                            GestureDetector(
                              key: const Key('login_go_register_btn'),
                              onTap: widget.onOpenRegister,
                              child: Text(
                                'Daftar sekarang',
                                style: tt.bodySmall?.copyWith(
                                  color: JinawiColors.emeraldPrimary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  final VoidCallback onRegisterSuccess;
  final VoidCallback onBackToLogin;

  const RegisterScreen({
    super.key,
    required this.onRegisterSuccess,
    required this.onBackToLogin,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _agreeTerms = true;
  bool _loading = false;
  String? _errorMsg;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitRegister() async {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final pass = _passCtrl.text;
    final confirm = _confirmPassCtrl.text;

    if (name.isEmpty || email.isEmpty || phone.isEmpty) {
      setState(() => _errorMsg = tr('Lengkapi nama, email, dan nomor HP.'));
      return;
    }
    if (pass.length < 4) {
      setState(() => _errorMsg = tr('Password minimal 4 karakter.'));
      return;
    }
    if (pass != confirm) {
      setState(() => _errorMsg = tr('Konfirmasi password tidak cocok.'));
      return;
    }
    if (!_agreeTerms) {
      setState(
        () => _errorMsg =
            tr('Setujui Syarat & Ketentuan terlebih dahulu untuk mendaftar.'),
      );
      return;
    }

    setState(() {
      _loading = true;
      _errorMsg = null;
    });
    await JinawiStorage().saveRegisteredAccount(
      fullName: name,
      email: email,
      phone: phone,
      password: pass,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    widget.onRegisterSuccess();
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFFF4FAF1),
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFF8FCF6),
                    Color(0xFFE7F5E1),
                    Color(0xFFCDEBC3),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(22, 10, 22, bottomPad + 24),
              child: Column(
                children: [
                  Row(
                    children: [
                      Material(
                        color: Colors.white.withValues(alpha: 0.9),
                        shape: const CircleBorder(),
                        child: IconButton(
                          onPressed: widget.onBackToLogin,
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: JinawiColors.emeraldDark,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: JinawiColors.emeraldDark,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.all(6),
                        child: Image.asset(
                          JinawiAssets.logo,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Jinawi',
                        style: tt.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: JinawiColors.emeraldDark,
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Bergabung dan mulai langkah\nmenuju pengelolaan keuangan lebih baik!',
                    textAlign: TextAlign.center,
                    style: tt.bodyMedium?.copyWith(
                      color: const Color(0xFF425D4A),
                      height: 1.38,
                    ),
                  ),
                  const SizedBox(height: 18),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: JinawiColors.emeraldDark
                              .withValues(alpha: 0.10),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daftar Akun',
                          style: tt.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: JinawiColors.emeraldDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Isi data berikut untuk membuat akun',
                          style: tt.bodySmall?.copyWith(
                            color: const Color(0xFF667B6C),
                          ),
                        ),
                        const SizedBox(height: 16),

                        _AuthInputField(
                          fieldKey: const Key('reg_name_input'),
                          controller: _nameCtrl,
                          hintText: tr('Nama Lengkap'),
                          icon: Icons.person_outline_rounded,
                        ),
                        const SizedBox(height: 10),
                        _AuthInputField(
                          fieldKey: const Key('reg_email_input'),
                          controller: _emailCtrl,
                          hintText: tr('Email'),
                          icon: Icons.mail_outline_rounded,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 10),
                        _AuthInputField(
                          fieldKey: const Key('reg_phone_input'),
                          controller: _phoneCtrl,
                          hintText: tr('Nomor HP'),
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 10),
                        _AuthInputField(
                          fieldKey: const Key('reg_password_input'),
                          controller: _passCtrl,
                          hintText: tr('Password'),
                          icon: Icons.lock_outline_rounded,
                          obscureText: _obscurePass,
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => _obscurePass = !_obscurePass),
                            icon: Icon(
                              _obscurePass
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 20,
                              color: const Color(0xFF6B7F71),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _AuthInputField(
                          fieldKey: const Key('reg_confirm_password_input'),
                          controller: _confirmPassCtrl,
                          hintText: tr('Konfirmasi Password'),
                          icon: Icons.lock_outline_rounded,
                          obscureText: _obscureConfirm,
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscureConfirm = !_obscureConfirm,
                            ),
                            icon: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 20,
                              color: const Color(0xFF6B7F71),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        InkWell(
                          onTap: () =>
                              setState(() => _agreeTerms = !_agreeTerms),
                          borderRadius: BorderRadius.circular(8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 24,
                                height: 24,
                                child: Checkbox(
                                  value: _agreeTerms,
                                  onChanged: (v) =>
                                      setState(() => _agreeTerms = v ?? true),
                                  activeColor: JinawiColors.emeraldPrimary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Saya setuju dengan Syarat & Ketentuan dan Kebijakan Privasi',
                                  style: tt.bodySmall?.copyWith(
                                    color: const Color(0xFF3E5245),
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        if (_errorMsg != null) ...[
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFEDED),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _errorMsg!,
                              style: tt.bodySmall?.copyWith(
                                color: const Color(0xFFB42318),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 16),

                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: FilledButton(
                            key: const Key('reg_submit_btn'),
                            onPressed: _loading ? null : _submitRegister,
                            style: FilledButton.styleFrom(
                              backgroundColor: JinawiColors.emeraldPrimary,
                              foregroundColor: Colors.white,
                              shape: const StadiumBorder(),
                            ),
                            child: _loading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Daftar Sekarang',
                                        style: tt.titleSmall?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Sudah punya akun? ',
                              style: tt.bodySmall?.copyWith(
                                color: const Color(0xFF5D7063),
                              ),
                            ),
                            GestureDetector(
                              key: const Key('reg_go_login_btn'),
                              onTap: widget.onBackToLogin,
                              child: Text(
                                'Masuk di sini',
                                style: tt.bodySmall?.copyWith(
                                  color: JinawiColors.emeraldPrimary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthInputField extends StatelessWidget {
  final Key? fieldKey;
  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;

  const _AuthInputField({
    this.fieldKey,
    required this.controller,
    required this.hintText,
    required this.icon,
    this.obscureText = false,
    this.keyboardType,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: fieldKey,
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: const TextStyle(
        fontSize: 14,
        color: Color(0xFF1F3327),
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          fontSize: 13.5,
          color: Color(0xFF8A9D90),
        ),
        prefixIcon: Icon(icon, size: 20, color: const Color(0xFF5B7363)),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0xFFF6FAF5),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFDCE7DA)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFDCE7DA)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: JinawiColors.emeraldPrimary,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

