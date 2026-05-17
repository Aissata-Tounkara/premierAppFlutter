import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'essaie/login.dart';
import 'essaie/inscription.dart';
import 'essaie/liste_desProduits.dart';
import 'services/cart_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // le code en haut c'est pour demander a flutter d'attendre que firebase soit completement recharger 

  final cartService = CartService();
  runApp(MyApp(cartService: cartService));
}
// ce code c'est pour crée le gestionnaire du panier une seule fois

class MyApp extends StatelessWidget {
  final CartService cartService;
  const MyApp({super.key, required this.cartService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // pour enlever le bandeau de debug en haut a droite
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const Login(),
        '/inscription': (context) => const Inscription(),
        '/liste_desProduits': (context) => ListeDesProduits(
          cartService: cartService,
        ),
      },
    );
  }
}