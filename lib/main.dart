// lib/main.dart
import 'package:flutter/material.dart';
import 'package:gestion_produit/LoginPage.dart';
import 'package:gestion_produit/ProductListPage.dart';
import 'package:gestion_produit/services/LoginService.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestion Produits',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        primaryColor: Colors.blue[600],
        visualDensity: VisualDensity.adaptivePlatformDensity,
        // Configuration du thème global
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[600],
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.blue[600]!),
          ),
        ),
      ),
      // Utiliser un FutureBuilder pour vérifier l'état de connexion
      home: FutureBuilder<bool>(
        future: LoginService.isLoggedIn(),
        builder: (context, snapshot) {
          // Pendant le chargement
          if (snapshot.connectionState == ConnectionState.waiting) {
            return SplashScreen();
          }
          
          // Si l'utilisateur est connecté, aller à la page des produits
          if (snapshot.hasData && snapshot.data == true) {
            return ProductListPage();
          }
          
          // Sinon, afficher la page de connexion
          return LoginPage();
        },
      ),
      // Routes nommées pour une navigation plus facile
      routes: {
        '/login': (context) => LoginPage(),
        '/products': (context) => ProductListPage(),
      },
    );
  }
}

// Écran de chargement simple
class SplashScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[600],
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_bag,
              size: 100,
              color: Colors.white,
            ),
            SizedBox(height: 20),
            Text(
              'Gestion Produits',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 40),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}