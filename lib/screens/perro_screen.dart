import 'package:flutter/material.dart';
import '../services/api_service.dart';

class PerroScreen extends StatefulWidget {
  const PerroScreen({super.key});

  @override
  State<PerroScreen> createState() => _PerroScreenState();
}

class _PerroScreenState extends State<PerroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _razaCtrl = TextEditingController();
  final _edadCtrl = TextEditingController();

  List<dynamic> _propietarios = [];
  String? _propietarioSeleccionado;
  bool _cargandoPropietarios = true;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _cargarPropietarios();
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _razaCtrl.dispose();
    _edadCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargarPropietarios() async {
    try {
      final data = await ApiService.getPropietarios();
      setState(() {
        _propietarios = data;
        _cargandoPropietarios = false;
      });
    } catch (e) {
      setState(() => _cargandoPropietarios = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudieron cargar los propietarios')),
        );
      }
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    try {
      await ApiService.createPerro({
        'nombre': _nombreCtrl.text.trim(),
        'raza': _razaCtrl.text.trim(),
        'edad': int.parse(_edadCtrl.text.trim()),
        'propietario': _propietarioSeleccionado,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Perro registrado correctamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Perro')),
      body: _cargandoPropietarios
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Datos del paciente',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _nombreCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Nombre *',
                                prefixIcon: Icon(Icons.pets),
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'El nombre es requerido' : null,
                              textCapitalization: TextCapitalization.words,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _razaCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Raza *',
                                prefixIcon: Icon(Icons.category),
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'La raza es requerida' : null,
                              textCapitalization: TextCapitalization.words,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _edadCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Edad (años) *',
                                prefixIcon: Icon(Icons.cake),
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'La edad es requerida';
                                if (int.tryParse(v.trim()) == null) return 'Ingrese un número válido';
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            DropdownButtonFormField<String>(
                              value: _propietarioSeleccionado,
                              decoration: const InputDecoration(
                                labelText: 'Propietario *',
                                prefixIcon: Icon(Icons.person),
                                border: OutlineInputBorder(),
                              ),
                              items: _propietarios.map<DropdownMenuItem<String>>((p) {
                                return DropdownMenuItem<String>(
                                  value: p['_id'].toString(),
                                  child: Text(p['nombre'].toString()),
                                );
                              }).toList(),
                              onChanged: (val) => setState(() => _propietarioSeleccionado = val),
                              validator: (v) => v == null ? 'Seleccione un propietario' : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      icon: _guardando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.save),
                      label: Text(_guardando ? 'Guardando...' : 'Guardar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: _guardando ? null : _guardar,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
