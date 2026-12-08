import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

final ValueNotifier<bool> sedangRegister = ValueNotifier<bool>(false);

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final pwController = TextEditingController();
  final auth = FirebaseAuth.instance;

  bool isLogin = true;
  bool loading = false;
  bool sembunyikanPw = true;

  @override
  void dispose() {
    emailController.dispose();
    pwController.dispose();
    super.dispose();
  }

  void tampilPesan(String pesan, {bool error = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        behavior: SnackBarBehavior.floating,
        backgroundColor: error ? Colors.red.shade600 : Colors.green.shade600,
      ),
    );
  }

  bool inputValid() {
    if (emailController.text.trim().isEmpty || pwController.text.isEmpty) {
      tampilPesan('Email dan Password harus diisi');
      return false;
    }
    return true;
  }

  Future<void> _login() async {
    if (!inputValid()) return;
    setState(() => loading = true);
    try {
      await auth.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: pwController.text,
      );
    } on FirebaseAuthException catch (e) {
      debugPrint('LOGIN ERROR: ${e.code} | ${e.message}');
      if (e.code == 'invalid-credential' ||
          e.code == 'wrong-password' ||
          e.code == 'user-not-found') {
        tampilPesan('Email dan Password Salah');
      } else {
        tampilPesan('${e.code}: ${e.message}');
      }
    } catch (e) {
      debugPrint('LOGIN ERROR LAIN: $e');
      tampilPesan('Error: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _register() async {
    if (!inputValid()) return;
    setState(() => loading = true);
    sedangRegister.value = true;
    try {
      await auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: pwController.text,
      );
      await auth.signOut();
      if (!mounted) return;
      setState(() {
        isLogin = true;
        pwController.clear();
      });
      tampilPesan('Registrasi berhasil, silakan login', error: false);
    } on FirebaseAuthException catch (e) {
      debugPrint('REGISTER ERROR: ${e.code} | ${e.message}');
      if (e.code == 'email-already-in-use') {
        tampilPesan('Email sudah digunakan');
      } else if (e.code == 'weak-password') {
        tampilPesan('Password kurang dari 6 karakter');
      } else if (e.code == 'invalid-email') {
        tampilPesan('Format email tidak valid');
      } else {
        tampilPesan('${e.code}: ${e.message}');
      }
    } catch (e) {
      debugPrint('REGISTER ERROR LAIN: $e');
      tampilPesan('Error: $e');
    } finally {
      sedangRegister.value = false;
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.indigo.shade700,
              Colors.blue.shade400,
              Colors.cyan.shade300,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Card(
                  elevation: 10,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 38,
                          backgroundColor: warna.primaryContainer,
                          child: Icon(
                            isLogin
                                ? Icons.lock_open_rounded
                                : Icons.person_add_alt_1_rounded,
                            size: 38,
                            color: warna.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isLogin ? 'Selamat Datang' : 'Buat Akun Baru',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isLogin
                              ? 'Login untuk melanjutkan'
                              : 'Isi data untuk mendaftar',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                        const SizedBox(height: 20),
                        SegmentedButton<bool>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(value: true, label: Text('Login')),
                            ButtonSegment(value: false, label: Text('Register')),
                          ],
                          selected: {isLogin},
                          onSelectionChanged: loading
                              ? null
                              : (s) => setState(() => isLogin = s.first),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: 'Email',
                            prefixIcon: const Icon(Icons.email_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: pwController,
                          obscureText: sembunyikanPw,
                          onSubmitted: (_) => loading
                              ? null
                              : (isLogin ? _login() : _register()),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                () => sembunyikanPw = !sembunyikanPw,
                              ),
                              icon: Icon(
                                sembunyikanPw
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                              ),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: FilledButton(
                            onPressed: loading
                                ? null
                                : (isLogin ? _login : _register),
                            style: FilledButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: loading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    isLogin ? 'Login' : 'Register',
                                    style: const TextStyle(fontSize: 16),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: loading
                              ? null
                              : () => setState(() => isLogin = !isLogin),
                          child: Text(
                            isLogin
                                ? 'Belum punya akun? Register'
                                : 'Sudah punya akun? Login',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}