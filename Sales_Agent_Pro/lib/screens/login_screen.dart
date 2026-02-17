import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/rep_model.dart';
import '../config/app_config.dart';
import '../theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _isLoading = false;
  String? _error;
  late AnimationController _animCtrl;
  late Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fadeIn = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
  }

  @override
  void dispose() { _animCtrl.dispose(); _phoneCtrl.dispose(); _passCtrl.dispose(); super.dispose(); }

  Future<void> _login() async {
    final phone = _phoneCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    if (phone.isEmpty || pass.isEmpty) { setState(() => _error = 'Enter phone/email and password'); return; }

    setState(() { _isLoading = true; _error = null; });

    final reps = AppConfig.demoReps.map((r) => SalesRep.fromJson(r)).toList();
    SalesRep? match;
    for (final rep in reps) {
      if ((rep.phone.contains(phone) || rep.email == phone || rep.id.toLowerCase() == phone.toLowerCase()) && rep.password == pass) {
        match = rep; break;
      }
    }

    await Future.delayed(const Duration(milliseconds: 800));

    if (match != null) {
      final provider = context.read<AppProvider>();
      await provider.login(match);
      if (context.mounted) Navigator.pushReplacementNamed(context, '/home');
    } else {
      setState(() { _error = 'Invalid credentials. Try phone: 9000000001, pass: 1234'; _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: FadeTransition(
                opacity: _fadeIn,
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(
                    width: 72, height: 72,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 8))]),
                    child: const Icon(Icons.storefront_rounded, color: AppTheme.primary, size: 38),
                  ),
                  const SizedBox(height: 14),
                  const Text('Sales Agent Pro', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.8)),
                  const SizedBox(height: 2),
                  Text(AppConfig.companyName, style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.7), letterSpacing: 1.0, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 36),

                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 30, offset: const Offset(0, 10))]),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      const Text('Sign In', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                      const SizedBox(height: 2),
                      const Text('Enter your credentials to continue', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                      const SizedBox(height: 20),

                      TextField(
                        controller: _phoneCtrl, keyboardType: TextInputType.phone,
                        style: const TextStyle(fontSize: 14),
                        decoration: InputDecoration(
                          labelText: 'Phone / Email / Rep ID', hintText: '9000000001',
                          prefixIcon: const Icon(Icons.person_outline, size: 20),
                          filled: true, fillColor: AppTheme.surface,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.primary, width: 1.5)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        ),
                      ),
                      const SizedBox(height: 12),

                      TextField(
                        controller: _passCtrl, obscureText: _obscure, style: const TextStyle(fontSize: 14),
                        onSubmitted: (_) => _login(),
                        decoration: InputDecoration(
                          labelText: 'Password', hintText: '\u2022\u2022\u2022\u2022',
                          prefixIcon: const Icon(Icons.lock_outline, size: 20),
                          suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, size: 20), onPressed: () => setState(() => _obscure = !_obscure)),
                          filled: true, fillColor: AppTheme.surface,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.primary, width: 1.5)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        ),
                      ),
                      const SizedBox(height: 6),

                      Align(alignment: Alignment.centerRight,
                        child: TextButton(onPressed: () {},
                          style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                          child: const Text('Forgot Password?', style: TextStyle(fontSize: 11, color: AppTheme.primary)))),
                      const SizedBox(height: 8),

                      if (_error != null) Container(
                        padding: const EdgeInsets.all(8), margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(color: AppTheme.error.withOpacity(0.06), borderRadius: BorderRadius.circular(8)),
                        child: Row(children: [
                          const Icon(Icons.error_outline, color: AppTheme.error, size: 15), const SizedBox(width: 6),
                          Expanded(child: Text(_error!, style: const TextStyle(fontSize: 11, color: AppTheme.error))),
                        ]),
                      ),

                      SizedBox(height: 48, child: ElevatedButton(
                        onPressed: _isLoading ? null : _login,
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: Colors.white,
                          disabledBackgroundColor: AppTheme.primary.withOpacity(0.6),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
                        child: _isLoading
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Text('Sign In', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      )),
                    ]),
                  ),

                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                    child: Column(children: [
                      const Text('Demo Credentials', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text('Phone: 9000000001  |  Password: 1234', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 10)),
                      Text('6 reps available: Babu, Kishan, Sunita, Arun, Divya, Ravi (MGR)', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 9)),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  Text('v${AppConfig.appVersion}', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
