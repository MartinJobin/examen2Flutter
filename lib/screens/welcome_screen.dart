import 'package:flutter/material.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bienvenido')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Sistema de Citas Médicas',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),
              
              // Botón Login
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/login'),
                child: const Text('Iniciar Sesión'),
              ),
              const SizedBox(height: 10),
              
              // Botón Registro
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/registro'),
                child: const Text('Registrarse'),
              ),
              const SizedBox(height: 50),
              
              // Información del desarrollador
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Column(
                  children: [
                    Text('👨‍💻 Desarrollador: Jobin Martin Arévalo Manosalvas'),
                    Text('📌 GitHub: @MartinJobin'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}