import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // 🔐 LOGIN
  Future<String> login(String email, String password) async {
    if (email.isEmpty) return "Veuillez entrer votre email";
    if (!isValidEmail(email)) return "Email invalide";
    if (password.isEmpty) return "Veuillez entrer votre mot de passe";

    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return "OK";
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') return "Email introuvable";
      if (e.code == 'wrong-password') return "Mot de passe incorrect";
      if (e.code == 'invalid-email') return "Email invalide";
      if (e.code == 'invalid-credential') return "Email ou mot de passe incorrect";
      return "Erreur : ${e.message}";
    }
  }

  // 📝 REGISTER
  Future<String> register(String name, String email, String password) async {
    if (name.isEmpty) return "Veuillez entrer votre nom";
    if (email.isEmpty) return "Veuillez entrer votre email";
    if (!isValidEmail(email)) return "Email invalide";
    if (password.isEmpty) return "Veuillez entrer votre mot de passe";
    if (!isValidPassword(password)) {
      return "Le mot de passe doit contenir une majuscule, une minuscule et un chiffre";
    }

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Sauvegarder le nom dans le profil Firebase
      await credential.user?.updateDisplayName(name);

      // 👇 Sauvegarde dans Firestore (DOIT être à l'intérieur du try)
      await FirebaseFirestore.instance
          .collection('users')
          .doc(credential.user!.uid)
          .set({
        'name': name,
        'email': email,
        'createdAt': DateTime.now().toIso8601String(),
      });

      return "OK";

    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') return "Email déjà utilisé";
      if (e.code == 'weak-password') return "Mot de passe trop faible (6 caractères min)";
      if (e.code == 'invalid-email') return "Email invalide";
      return "Erreur : ${e.message}";
    }
  }

  // 🚪 DÉCONNEXION
  Future<void> logout() async {
    await _auth.signOut();
  }

  // 👤 UTILISATEUR CONNECTÉ
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // 📧 VALIDATION EMAIL
  bool isValidEmail(String email) {
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return regex.hasMatch(email);
  }

  // 🔑 VALIDATION PASSWORD
  bool isValidPassword(String password) {
    bool hasUppercase = password.contains(RegExp(r'[A-Z]'));
    bool hasLowercase = password.contains(RegExp(r'[a-z]'));
    bool hasNumber = password.contains(RegExp(r'[0-9]'));
    return hasUppercase && hasLowercase && hasNumber;
  }
}