import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ServiciosScreen extends StatefulWidget {
  const ServiciosScreen({super.key});

  @override
  State<ServiciosScreen> createState() => _ServiciosScreenState();
}

class _ServiciosScreenState extends State<ServiciosScreen> {
  List<dynamic> _servicios = [];
  bool _isLoading = true;
  String _error = '';

  // ✅ URL CORRECTA (la que ves en el navegador)
  final String _apiUrl = 'https://jritsqmet.github.io/web-api/medico.json';

  @override
  void initState() {
    super.initState();
    _fetchServicios();
  }

  Future<void> _fetchServicios() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      print('📡 Conectando a: $_apiUrl');
      final response = await http.get(Uri.parse(_apiUrl));
      print('📡 Código: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📡 Claves en JSON: ${data.keys}');
        
        setState(() {
          // ✅ CLAVE CORRECTA: 'servicio_medico'
          _servicios = data['servicio_medico'] ?? [];
          _isLoading = false;
        });
        print('✅ Servicios cargados: ${_servicios.length}');
      } else {
        setState(() {
          _error = 'Error ${response.statusCode} - No se encontró la API';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error de conexión: $e';
        _isLoading = false;
      });
      print('❌ Error: $e');
    }
  }

  void _showDetail(Map<String, dynamic> servicio) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(servicio['nombre'] ?? 'Servicio'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetail('🏥 Nombre', servicio['nombre']),
              _buildDetail('📝 Descripción', servicio['descripcion']),
              _buildDetail('⏰ Horario', servicio['horario']),
              _buildDetail('🏢 Proveedor', servicio['proveedor']?['nombre']),
              _buildDetail('📍 Ciudad', servicio['proveedor']?['ubicacion']?['ciudad']),
              _buildDetail('📞 Teléfono', servicio['contacto']?['telefono']),
              _buildDetail('📧 Email', servicio['contacto']?['email']),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetail(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text(
        '$label: ${value ?? 'N/A'}',
        style: const TextStyle(fontSize: 14),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Servicios Médicos'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchServicios,
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 20),
                  Text('Cargando servicios...'),
                ],
              ),
            )
          : _error.isNotEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 60, color: Colors.red),
                        const SizedBox(height: 20),
                        Text(
                          _error,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _fetchServicios,
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                )
              : _servicios.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.medical_services, size: 60, color: Colors.grey),
                          SizedBox(height: 20),
                          Text('No hay servicios disponibles'),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _servicios.length,
                      itemBuilder: (context, index) {
                        final item = _servicios[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: ListTile(
                            leading: const Icon(Icons.medical_services, color: Colors.blue),
                            title: Text(
                              item['nombre'] ?? 'Sin nombre',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              item['horario'] ?? 'Horario no disponible',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: () => _showDetail(item),
                          ),
                        );
                      },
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
            onTap: () {
              Navigator.pushReplacementNamed(context, '/citas');
            },
          ),
          ListTile(
            leading: const Icon(Icons.medical_services),
            title: const Text('Servicios'),
            tileColor: Colors.grey[200],
            onTap: () => Navigator.pop(context),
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