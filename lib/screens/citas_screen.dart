import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:uuid/uuid.dart';

class CitasScreen extends StatefulWidget {
  const CitasScreen({super.key});

  @override
  State<CitasScreen> createState() => _CitasScreenState();
}

class _CitasScreenState extends State<CitasScreen> {
  final TextEditingController _especialidad = TextEditingController();
  final TextEditingController _dia = TextEditingController();
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  bool _isLoading = false;

  Future<void> _guardarCita() async {
    if (_especialidad.text.isEmpty || _dia.text.isEmpty) {
      _showAlert('Error', 'Completa todos los campos');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final String id = const Uuid().v4();
      await _db.child('citas/$id').set({
        'id': id,
        'especialidad': _especialidad.text.trim(),
        'dia': _dia.text.trim(),
        'fechaCreacion': DateTime.now().toIso8601String(),
      });

      _especialidad.clear();
      _dia.clear();
      _showAlert('Éxito', ' Cita guardada');
    } catch (e) {
      _showAlert('Error', ' $e');
    }

    setState(() => _isLoading = false);
  }

  void _showAlert(String title, String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Citas Médicas')),
      drawer: _buildDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Nueva Cita',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('ID: Auto-generado'),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _especialidad,
              decoration: const InputDecoration(
                labelText: 'Especialidad',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _dia,
              decoration: const InputDecoration(
                labelText: 'Día (ej: 15/07/2026)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _guardarCita,
                    child: const Text('Guardar Cita'),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.blue),
            child: Text(
              'Citas Médicas',
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: const Text('Citas'),
            tileColor: Colors.grey[200],
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.medical_services),
            title: const Text('Servicios'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/servicios');
            },
          ),
          ListTile(
            leading: const Icon(Icons.list_alt),
            title: const Text('Mis Citas'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/ver_citas');
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Cerrar Sesión',
                style: TextStyle(color: Colors.red)),
            onTap: () async {
              await FirebaseAuth.instance.signOut();
              if (mounted) Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
    );
  }
}
