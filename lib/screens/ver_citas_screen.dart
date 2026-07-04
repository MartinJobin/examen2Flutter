import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class VerCitasScreen extends StatefulWidget {
  const VerCitasScreen({super.key});

  @override
  State<VerCitasScreen> createState() => _VerCitasScreenState();
}

class _VerCitasScreenState extends State<VerCitasScreen> {
  List<Map<dynamic, dynamic>> _citas = [];
  bool _cargando = true;
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  @override
  void initState() {
    super.initState();
    _cargarCitas();
  }

  Future<void> _cargarCitas() async {
    setState(() => _cargando = true);
    try {
      final snapshot = await _db.child('citas').get();
      if (snapshot.exists) {
        final data = snapshot.value as Map?;
        if (data != null) {
          _citas = data.entries.map((e) {
            return {'id': e.key, ...Map<String, dynamic>.from(e.value)};
          }).toList();
        }
      }
    } catch (e) {
      print('Error: $e');
    }
    setState(() => _cargando = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Citas'), backgroundColor: Colors.blue),
      drawer: _buildDrawer(),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _citas.isEmpty
              ? const Center(child: Text('No hay citas'))
              : ListView.builder(
                  itemCount: _citas.length,
                  itemBuilder: (context, index) {
                    final cita = _citas[index];
                    return ListTile(
                      title: Text(cita['especialidad'] ?? 'Sin especialidad'),
                      subtitle: Text(' ${cita['dia'] ?? 'Sin fecha'}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await _db.child('citas/${cita['id']}').remove();
                          _cargarCitas();
                        },
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.blue),
            child: Text('Citas Médicas', style: TextStyle(color: Colors.white, fontSize: 24)),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: const Text('Nueva Cita'),
            onTap: () => Navigator.pushReplacementNamed(context, '/citas'),
          ),
          ListTile(
            leading: const Icon(Icons.list_alt),
            title: const Text('Mis Citas'),
            tileColor: Colors.grey[200],
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.medical_services),
            title: const Text('Servicios'),
            onTap: () => Navigator.pushNamed(context, '/servicios'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red)),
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