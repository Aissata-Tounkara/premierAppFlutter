import 'package:flutter/material.dart';
import 'package:essaie_1/services/auth_service.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final AuthService authService = AuthService();
  bool isLoading = false;

  String? emailError;
  String? passwordError;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void login() async  {

    setState(() {
      isLoading = true;
      emailError = null;
      passwordError = null;
    });

    final result = await authService.login(
      emailController.text,
      passwordController.text,
    );
    setState(() {
    isLoading = false;
  });

    if (result == "OK") {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Connexion réussie")),
      );

      Navigator.pushNamed(context, '/liste_desProduits');

    } else {

      setState(() {

        if (result.toLowerCase().contains("email")) {
          emailError = result;
        } else {
          passwordError = result;
        }

      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connexion'),
      ),

      body: Container(
  width: double.infinity,
  height: double.infinity,
  color: Colors.black87,

 child:  SingleChildScrollView(
  padding: const EdgeInsets.all(20),
  child: Column(
    mainAxisAlignment: MainAxisAlignment.start,
    children: [
    const SizedBox(height: 60),
      const Text(
        'CONNEXION',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: 3,
          shadows: [
            Shadow(color: Color(0xFFE040FB), blurRadius: 15),
            Shadow(color: Color(0xFF7C3AED), blurRadius: 30),
          ],
        ),
      ),

      const SizedBox(height: 30),

      // 📧 EMAIL
      TextField(
        controller: emailController,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white.withOpacity(0.1),
          labelText: "Email",
          labelStyle: const TextStyle(color: Colors.white70),
          prefixIcon: const Icon(Icons.email_outlined, color: Colors.white70),
          errorText: emailError,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE040FB), width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent),
          ),
        ),
      ),

      const SizedBox(height: 15),

      // 🔑 PASSWORD
      TextField(
        controller: passwordController,
        obscureText: true,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white.withOpacity(0.1),
          labelText: "Mot de passe",
          labelStyle: const TextStyle(color: Colors.white70),
          prefixIcon: const Icon(Icons.lock_outline, color: Colors.white70),
          errorText: passwordError,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE040FB), width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent),
          ),
        ),
      ),

      const SizedBox(height: 30),

      // ✅ Bouton Connexion
      SizedBox(
        width: double.infinity,
        height: 50,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFB0176B), Color(0xFF7C3AED)],
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFE040FB).withOpacity(0.5),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: isLoading ? null : login,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Se connecter',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ),
          ),
        ),
      ),

      const SizedBox(height: 15),

      // 📝 Bouton Inscription
      SizedBox(
        width: double.infinity,
        height: 50,
        child: OutlinedButton(
          onPressed: () {
            Navigator.pushNamed(context, '/inscription');
          },
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xFFE040FB), width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            "S'inscrire",
            style: TextStyle(
              fontSize: 16,
              color: Colors.white,
              letterSpacing: 1.5,
            ),
          ),
        ),
      ),
    ],
  ),
),
),
    );
  }
}