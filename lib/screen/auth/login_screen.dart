import 'package:flutter/material.dart';
import '../../service/authService.dart'; // Perbaiki import
import '../../widgets/custom_text_field.dart';
import '../../widgets/auth_icon.dart';
import 'forgot_password_screen.dart';
import 'signup_screen.dart';
import '../beranda/beranda_screen.dart';
import '../../service/shared_preferences_service.dart'; // Perbaiki import

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  Future<void> _login() async {
    // Validasi input
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showError("Email dan password wajib diisi!");
      return;
    }

    setState(() => _isLoading = true);
    
    final result = await LocalAuthService.login(
      email: _emailController.text,
      password: _passwordController.text,
    );
    
    setState(() => _isLoading = false);

    // Periksa jika result null
    if (result == null) {
      _showError("Terjadi kesalahan. Silakan coba lagi.");
      return;
    }

    // Periksa jika login berhasil
    if (result['success'] == true && result['access_token'] != null) {
      // Simpan token ke SharedPreferences
      await SharedPreferencesService.setToken(result['access_token']!);
      
      // Simpan data user
      if (result['user'] != null) {
        await SharedPreferencesService.setUserData(result['user']!);
        
        // Simpan data individual untuk akses cepat
        if (result['user']['id'] != null) {
          await SharedPreferencesService.setUserId(result['user']['id'] as int);
        }
        if (result['user']['email'] != null) {
          await SharedPreferencesService.setEmail(result['user']['email'] as String);
        }
        if (result['user']['name'] != null) {
          await SharedPreferencesService.setName(result['user']['name'] as String);
        }
      }
      
      // Navigasi ke Beranda
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Beranda()),
      );
    } else {
      // Tampilkan error message dari result
      _showError(result['message'] ?? 'Login gagal');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF7AC3FF),
      body: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 300),
          decoration: const BoxDecoration(
            color: Color(0xFFF1FCFF),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(80),
              topRight: Radius.circular(80),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(40.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Login",
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),

                CustomTextField(
                  controller: _emailController,
                  hint: "Email",
                  icon: Icons.email_outlined,
                ),
                const SizedBox(height: 24),
                CustomTextField(
                  controller: _passwordController,
                  hint: "Password",
                  icon: Icons.lock_outline,
                  isPassword: true,
                  obscureText: _obscurePassword,
                  toggleObscure: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),

                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ForgotPasswordScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      "Forgot Password?",
                      style: TextStyle(
                        color: Color(0xFF7AC3FF),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7AC3FF),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _isLoading ? null : _login,
                    child: _isLoading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : const Text("Login"),
                  ),
                ),

                const SizedBox(height: 16),
                Row(
                  children: const [
                    Expanded(child: Divider(thickness: 1)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text("Or sign up with"),
                    ),
                    Expanded(child: Divider(thickness: 1)),
                  ],
                ),
                const SizedBox(height: 18),

                // Row(
                //   mainAxisAlignment: MainAxisAlignment.center,
                //   children: const [
                //     AuthIcon("assets/images/logoX.png"),
                //     SizedBox(width: 20),
                //     AuthIcon("assets/images/logoGoogle.png"),
                //   ],
                // ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have an account? "),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignUpPage(),
                          ),
                        );
                      },
                      child: const Text(
                        "Sign Up",
                        style: TextStyle(
                          color: Color.fromARGB(255, 78, 140, 188),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}