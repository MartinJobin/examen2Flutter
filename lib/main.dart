import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/citas_screen.dart';
import 'screens/servicios_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // ✅ Para Web: Firebase ya está inicializado en index.html
  // Solo verificamos que esté disponible
  try {
    await Firebase.initializeApp();
    print("🔥 Firebase inicializado correctamente");
  } catch (e) {
    print("❌ Error al inicializar Firebase: $e");
    // Si falla, intentamos con opciones manuales
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyA_R1szpCxGzrdA1GlSttpmM1IeGGVzbUk",
        authDomain: "citas-medicas-examen.firebaseapp.com",
        databaseURL: "https://citas-medicas-examen-default-rtdb.firebaseio.com/",
        projectId: "citas-medicas-examen",
        storageBucket: "citas-medicas-examen.firebasestorage.app",
        messagingSenderId: "417959702455",
        appId: "1:417959702455:web:fa020400ee12fb4ef30232",
      ),
    );
    print("🔥 Firebase inicializado con opciones manuales");
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Citas Médicas',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/registro': (context) => const RegisterScreen(),
        '/citas': (context) => const CitasScreen(),
        '/servicios': (context) => const ServiciosScreen(),
      },
    );
  }
}