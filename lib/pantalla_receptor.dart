import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

class AlertaReceptorApp extends StatefulWidget {
  const AlertaReceptorApp({super.key});

  @override
  State<AlertaReceptorApp> createState() => _AlertaReceptorAppState();
}

class _AlertaReceptorAppState extends State<AlertaReceptorApp> {
  @override
  void initState() {
    super.initState();
    // ✅ Inicializar localización para español
    initializeDateFormatting('es_CO', null);
  }

  String formatearFecha(dynamic fecha) {
    if (fecha == null) return 'Fecha no disponible';
    try {
      DateTime fechaDate;

      // ✅ Si Firestore devuelve un Timestamp (lo normal)
      if (fecha is Timestamp) {
        fechaDate = fecha.toDate();
      }
      // ✅ Si Firestore devuelve un string tipo ISO8601 (casos antiguos)
      else if (fecha is String) {
        fechaDate = DateTime.tryParse(fecha) ?? DateTime.now();
      }
      // ✅ Si es otro tipo, no válido
      else {
        return 'Formato desconocido';
      }

      // Formato: 11 de noviembre de 2025, 10:38:11 a. m.
      final formato = DateFormat("d 'de' MMMM 'de' y, hh:mm:ss a", 'es_CO');
      return formato.format(fechaDate);
    } catch (e) {
      return 'Error al leer fecha';
    }
  }

  Color obtenerColorTipo(String tipo) {
    switch (tipo) {
      case 'Incendio':
        return Colors.red.shade400;
      case 'Emergencia médica':
        return Colors.pink.shade400;
      case 'Alteración del orden interno':
        return Colors.amber.shade700;
      default:
        return Colors.grey.shade600;
    }
  }

  IconData obtenerIconoTipo(String tipo) {
    switch (tipo) {
      case 'Incendio':
        return Icons.local_fire_department;
      case 'Emergencia médica':
        return Icons.favorite;
      case 'Alteración del orden interno':
        return Icons.warning;
      default:
        return Icons.error_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Alertas'),
        backgroundColor: const Color(0xFF007F5F),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('alertas')
            .orderBy('fecha', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('❌ Error al cargar las alertas.'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF007F5F)),
            );
          }

          final alertas = snapshot.data!.docs;

          if (alertas.isEmpty) {
            return const Center(child: Text('No hay alertas registradas.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: alertas.length,
            itemBuilder: (context, index) {
              final alerta = alertas[index].data() as Map<String, dynamic>;

              final tipo = alerta['tipo'] ?? 'Sin tipo';
              final personas = alerta['personas'] ?? 'No especificado';
              final ubicacion = alerta['ubicacion'] ?? 'Sin ubicación';
              final fecha = alerta['fecha']; // Puede ser Timestamp o null

              final color = obtenerColorTipo(tipo);
              final icono = obtenerIconoTipo(tipo);

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: color.withOpacity(0.15),
                    child: Icon(icono, color: color),
                  ),
                  title: Text(
                    tipo,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Personas: $personas',
                          style: const TextStyle(fontSize: 14),
                        ),
                        Text(
                          'Ubicación: $ubicacion',
                          style: const TextStyle(fontSize: 14),
                        ),
                        Text(
                          'Fecha: ${formatearFecha(fecha)}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
