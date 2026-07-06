import 'package:flutter/material.dart';
import '../models/app_data.dart';
import 'dashboard_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _namaCtrl = TextEditingController();
  final _noRumahCtrl = TextEditingController();
  final _noHpCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String _jenisQurban = 'kambing';
  String? _error;

  void _register() {
    setState(() => _error = null);

    if (_namaCtrl.text.isEmpty ||
        _noRumahCtrl.text.isEmpty ||
        _emailCtrl.text.isEmpty ||
        _passCtrl.text.isEmpty) {
      setState(() => _error = 'Semua field wajib diisi');
      return;
    }

    final emailExists =
        AppData.users.any((u) => u.email == _emailCtrl.text.trim());
    if (emailExists) {
      setState(() => _error = 'Email sudah terdaftar');
      return;
    }

    setState(() => _loading = true);

    Future.delayed(const Duration(milliseconds: 800), () {
      final newUser = UserModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        nama: _namaCtrl.text.trim(),
        noRumah: _noRumahCtrl.text.trim(),
        noHp: _noHpCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
        saldo: 0,
        jenis: _jenisQurban,
      );
      AppData.users.add(newUser);
      AppData.currentUser = newUser;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardPage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(28, 32, 28, 32),
                decoration: const BoxDecoration(
                  color: Color(0xFF00A86B),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.arrow_back,
                            color: Colors.white, size: 20),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Daftar Akun\nTabungan Qurban 🌙',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Bergabunglah bersama warga RT dalam program tabungan qurban',
                      style: TextStyle(
                        color: Color(0xFFCCF2E4),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_error != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEEEE),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline,
                                color: Color(0xFFCC0000), size: 18),
                            const SizedBox(width: 8),
                            Text(_error!,
                                style: const TextStyle(
                                    color: Color(0xFFCC0000), fontSize: 13)),
                          ],
                        ),
                      ),

                    _label('Nama Lengkap'),
                    _field(_namaCtrl, 'Masukkan nama lengkap',
                        Icons.person_outlined),
                    const SizedBox(height: 16),

                    _label('Nomor Rumah'),
                    _field(_noRumahCtrl, 'Contoh: A-01, B-03',
                        Icons.home_outlined),
                    const SizedBox(height: 16),

                    _label('Nomor HP'),
                    _field(_noHpCtrl, '08xxxxxxxxxx', Icons.phone_outlined,
                        type: TextInputType.phone),
                    const SizedBox(height: 16),

                    _label('Email'),
                    _field(_emailCtrl, 'email@contoh.com',
                        Icons.email_outlined,
                        type: TextInputType.emailAddress),
                    const SizedBox(height: 16),

                    _label('Password'),
                    TextField(
                      controller: _passCtrl,
                      obscureText: _obscure,
                      decoration: _inputDecoration(
                              '••••••••', Icons.lock_outline)
                          .copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: Colors.grey,
                          ),
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    _label('Pilih Jenis Qurban'),
                    const SizedBox(height: 10),

                    Row(
                      children: [
                        _qurbanOption(
                          'kambing',
                          '🐐',
                          'Kambing',
                          'Target Rp 1.200.000',
                        ),
                        const SizedBox(width: 12),
                        _qurbanOption(
                          'sapi',
                          '🐄',
                          'Sapi',
                          'Target Rp 3.500.000',
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _register,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00A86B),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        child: _loading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : const Text(
                                'Daftar Sekarang',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600),
                              ),
                      ),
                    ),

                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Sudah punya akun? ',
                            style:
                                TextStyle(color: Colors.grey, fontSize: 14)),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Text(
                            'Masuk',
                            style: TextStyle(
                              color: Color(0xFF00A86B),
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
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
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: Color(0xFF1A1A2E)),
      ),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String hint,
    IconData icon, {
    TextInputType type = TextInputType.text,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: type,
      decoration: _inputDecoration(hint, icon),
    );
  }

  Widget _qurbanOption(
      String value, String emoji, String label, String target) {
    final selected = _jenisQurban == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _jenisQurban = value),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selected
                ? const Color(0xFFE8FFF5)
                : const Color(0xFFF8F8F8),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color:
                  selected ? const Color(0xFF00A86B) : const Color(0xFFE0E0E0),
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 32)),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: selected
                      ? const Color(0xFF00A86B)
                      : const Color(0xFF1A1A2E),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                target,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
      prefixIcon: Icon(icon, color: const Color(0xFF00A86B), size: 20),
      filled: true,
      fillColor: const Color(0xFFF8F8F8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide:
            const BorderSide(color: Color(0xFF00A86B), width: 1.5),
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}