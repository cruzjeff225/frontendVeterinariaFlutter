import 'package:flutter/material.dart';
import '../services/api_service.dart';

class DetallePerroScreen extends StatefulWidget {
  final Map<String, dynamic> perro;

  const DetallePerroScreen({super.key, required this.perro});

  @override
  State<DetallePerroScreen> createState() => _DetallePerroScreenState();
}

class _DetallePerroScreenState extends State<DetallePerroScreen> {
  List<dynamic> _historial = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarHistorial();
  }

  Future<void> _cargarHistorial() async {
    setState(() => _cargando = true);
    try {
      final data = await ApiService.getHistorial(widget.perro['_id'].toString());
      setState(() {
        _historial = data;
        _cargando = false;
      });
    } catch (e) {
      setState(() => _cargando = false);
    }
  }

  void _mostrarFormConsulta() {
    final pesoCtrl = TextEditingController();
    final diagnosticoCtrl = TextEditingController();
    final tratamientoCtrl = TextEditingController();
    final observacionesCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool guardando = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Nueva Consulta',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: pesoCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Peso (kg)',
                        prefixIcon: Icon(Icons.monitor_weight),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: diagnosticoCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Diagnóstico *',
                        prefixIcon: Icon(Icons.medical_services),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'El diagnóstico es requerido' : null,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: tratamientoCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Tratamiento',
                        prefixIcon: Icon(Icons.medication),
                        border: OutlineInputBorder(),
                      ),
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: observacionesCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Observaciones',
                        prefixIcon: Icon(Icons.notes),
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      icon: guardando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.save),
                      label: Text(guardando ? 'Guardando...' : 'Guardar Consulta'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: guardando
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              setModalState(() => guardando = true);

                              try {
                                final body = {
                                  'perro': widget.perro['_id'].toString(),
                                  'diagnostico': diagnosticoCtrl.text.trim(),
                                };
                                if (pesoCtrl.text.isNotEmpty) {
                                  body['peso'] = pesoCtrl.text.trim();
                                }
                                if (tratamientoCtrl.text.isNotEmpty) {
                                  body['tratamiento'] = tratamientoCtrl.text.trim();
                                }
                                if (observacionesCtrl.text.isNotEmpty) {
                                  body['observaciones'] = observacionesCtrl.text.trim();
                                }

                                await ApiService.createHistorial(body);

                                if (ctx.mounted) Navigator.pop(ctx);
                                await _cargarHistorial();

                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Consulta registrada'),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                }
                              } catch (e) {
                                setModalState(() => guardando = false);
                                if (ctx.mounted) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                                  );
                                }
                              }
                            },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final perro = widget.perro;
    final propietario = perro['propietario'];

    return Scaffold(
      appBar: AppBar(title: Text(perro['nombre'] ?? 'Detalle')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _mostrarFormConsulta,
        icon: const Icon(Icons.add),
        label: const Text('Nueva Consulta'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E7D32).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.pets, size: 36, color: Color(0xFF2E7D32)),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              perro['nombre'] ?? '',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              perro['raza'] ?? '',
                              style: TextStyle(fontSize: 15, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  _infoRow(Icons.cake, 'Edad', '${perro['edad']} años'),
                  if (propietario != null) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'Propietario',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    _infoRow(Icons.person, 'Nombre', propietario['nombre'] ?? '—'),
                    if (propietario['telefono'] != null && propietario['telefono'].toString().isNotEmpty)
                      _infoRow(Icons.phone, 'Teléfono', propietario['telefono']),
                    if (propietario['correo'] != null && propietario['correo'].toString().isNotEmpty)
                      _infoRow(Icons.email, 'Correo', propietario['correo']),
                    if (propietario['direccion'] != null && propietario['direccion'].toString().isNotEmpty)
                      _infoRow(Icons.location_on, 'Dirección', propietario['direccion']),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Historial Clínico',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (_cargando)
            const Center(child: CircularProgressIndicator())
          else if (_historial.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.medical_information, size: 40, color: Colors.grey[400]),
                      const SizedBox(height: 8),
                      Text(
                        'Sin consultas registradas',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            ..._historial.map((registro) => _buildRegistroCard(registro)),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF2E7D32)),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w500)),
          Expanded(child: Text(value, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }

  Widget _buildRegistroCard(Map<String, dynamic> registro) {
    final fecha = registro['fecha'] != null
        ? DateTime.tryParse(registro['fecha'].toString())
        : null;
    final fechaStr = fecha != null
        ? '${fecha.day}/${fecha.month}/${fecha.year}'
        : 'Fecha desconocida';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 15, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(fechaStr, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  ],
                ),
                if (registro['peso'] != null)
                  Chip(
                    label: Text('${registro['peso']} kg'),
                    avatar: const Icon(Icons.monitor_weight, size: 14),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: const Color(0xFF2E7D32).withOpacity(0.1),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            _campoHistorial('Diagnóstico', registro['diagnostico'], Icons.medical_services),
            if (registro['tratamiento'] != null && registro['tratamiento'].toString().isNotEmpty)
              _campoHistorial('Tratamiento', registro['tratamiento'], Icons.medication),
            if (registro['observaciones'] != null && registro['observaciones'].toString().isNotEmpty)
              _campoHistorial('Observaciones', registro['observaciones'], Icons.notes),
          ],
        ),
      ),
    );
  }

  Widget _campoHistorial(String label, dynamic value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF2E7D32)),
          const SizedBox(width: 6),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          Expanded(
            child: Text(value?.toString() ?? '', style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
