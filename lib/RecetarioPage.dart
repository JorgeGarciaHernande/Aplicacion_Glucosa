// RecetarioPage.dart
import 'package:flutter/material.dart';

class RecetarioPage extends StatefulWidget {
  const RecetarioPage({super.key});

  @override
  State<RecetarioPage> createState() => _RecetarioPageState();
}

class _RecetarioPageState extends State<RecetarioPage> {
  late Future<List<Receta>> _future;
  final Set<int> _expanded = {}; // índices expandidos

  @override
  void initState() {
    super.initState();
    _future = _fetchRecetasDemo();
  }

  // --------- Simulador: reemplaza por tu fetch real ----------
  Future<List<Receta>> _fetchRecetasDemo() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return [
      // 🔹 Receta con 3 medicamentos
      Receta(
        medico: "Dra. Ramírez",
        fecha: DateTime(2025, 10, 18),
        pdfUrl: null,
        indicacionesGenerales:
            "Tomar cada medicamento a la misma hora todos los días. Mantener hidratación.",
        medicamentos: [
          Medicamento(
            nombre: "Metformina 850 mg",
            dosis: "1 tableta",
            frecuencia: "cada 12 h",
            duracion: "30 días",
            notas: "Tomar con alimentos.",
          ),
          Medicamento(
            nombre: "Glibenclamida 5 mg",
            dosis: "1 tableta",
            frecuencia: "cada 24 h",
            duracion: "30 días",
            notas: "Evitar si hay hipoglucemia.",
          ),
          Medicamento(
            nombre: "Atorvastatina 20 mg",
            dosis: "1 tableta",
            frecuencia: "por la noche",
            duracion: "60 días",
            notas: "No combinar con jugo de toronja.",
          ),
        ],
      ),

      // 🔹 Receta con 1 medicamento
      Receta(
        medico: "Dr. Pérez",
        fecha: DateTime(2025, 10, 13),
        pdfUrl: null,
        indicacionesGenerales: "Control de presión por las mañanas.",
        medicamentos: [
          Medicamento(
            nombre: "Lisinopril 10 mg",
            dosis: "1 tableta",
            frecuencia: "cada 24 h",
            duracion: "60 días",
          ),
        ],
      ),
    ];
  }
  // -----------------------------------------------------------

  String _fmtFecha(DateTime f) =>
      "${f.day.toString().padLeft(2, '0')}/${f.month.toString().padLeft(2, '0')}/${f.year}";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF7C4DFF),
        centerTitle: true,
        title: const Text(
          "Recetario",
          style: TextStyle(
            color: Colors.white, // ← Blanco puro
            fontWeight: FontWeight.bold, // ← Negritas
            fontSize: 20, // ← Un poco más grande y legible
          ),
        ),
      ),
      body: FutureBuilder<List<Receta>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const _LoadingList();
          }
          if (snap.hasError) {
            return _ErrorState(
              onRetry: () {
                setState(() => _future = _fetchRecetasDemo());
              },
            );
          }
          final data = snap.data ?? [];
          if (data.isEmpty) return const _EmptyState();

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: data.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final r = data[i];
              final isOpen = _expanded.contains(i);
              return _RecetaCard(
                receta: r,
                fechaTexto: _fmtFecha(r.fecha),
                expanded: isOpen,
                onToggle: () {
                  setState(() {
                    if (isOpen) {
                      _expanded.remove(i);
                    } else {
                      _expanded.add(i);
                    }
                  });
                },
                onPdfTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Descarga/visualización de PDF"),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF7C4DFF),
        icon: const Icon(Icons.sync),
        label: const Text(
          "Sincronizar",
          style: TextStyle(
            color: Colors.white, // ← Blanco para contraste
            fontWeight: FontWeight.bold, // ← Negritas
          ),
        ),
        onPressed: () {
          setState(() => _future = _fetchRecetasDemo());
        },
      ),
    );
  }
}

/* ==================== UI Widgets ==================== */

class _RecetaCard extends StatelessWidget {
  final Receta receta;
  final String fechaTexto;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onPdfTap;

  const _RecetaCard({
    required this.receta,
    required this.fechaTexto,
    required this.expanded,
    required this.onToggle,
    required this.onPdfTap,
  });

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).textTheme;
    final meds = receta.medicamentos;
    final medsCount = meds.length;

    // Resumen colapsado (centro):
    // - Si hay 1: muestra nombre y debajo: dosis • frecuencia • duración
    // - Si hay >1: muestra "N medicamentos" y debajo: primeros nombres
    String titleCenter;
    String subtitleCenter = "";
    if (medsCount == 1) {
      titleCenter = meds.first.nombre;
      subtitleCenter =
          "${meds.first.dosis} • ${meds.first.frecuencia} • ${meds.first.duracion}";
    } else {
      titleCenter = "$medsCount medicamentos";
      final nombres = meds.take(2).map((m) => m.nombre).join(", ");
      final restantes = medsCount - 2;
      subtitleCenter = restantes > 0 ? "$nombres +$restantes más" : nombres;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: const Color(0xFFF7F3FF),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Fecha (arriba)
                Row(
                  children: [
                    const Icon(Icons.event, size: 18, color: Colors.grey),
                    const SizedBox(width: 6),
                    Text(
                      fechaTexto,
                      style: base.labelMedium?.copyWith(
                        color: Colors.grey[700],
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.picture_as_pdf),
                      onPressed: onPdfTap,
                      tooltip: "Ver PDF",
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                // Medicamentos (centro)
                Text(
                  titleCenter,
                  style: base.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Colors.black87,
                  ),
                ),
                if (subtitleCenter.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitleCenter,
                    style: base.bodyMedium?.copyWith(color: Colors.black54),
                  ),
                ],

                // Doctor (abajo a la derecha)
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Spacer(),
                    Text(
                      receta.medico,
                      style: base.bodySmall?.copyWith(
                        color: Colors.black54,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                // Contenido expandido (lista completa de medicamentos + indicaciones)
                AnimatedCrossFade(
                  firstChild: const SizedBox.shrink(),
                  secondChild: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Divider(height: 18),

                        // Lista de medicamentos en columnas clave:valor
                        ...meds.map((m) => _MedBlock(m: m)).toList(),

                        if (receta.indicacionesGenerales != null &&
                            receta.indicacionesGenerales!
                                .trim()
                                .isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            "Indicaciones",
                            style: base.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            receta.indicacionesGenerales!,
                            style: base.bodyMedium,
                          ),
                        ],

                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: onToggle,
                            icon: const Icon(Icons.expand_less),
                            label: const Text("Minimizar"),
                          ),
                        ),
                      ],
                    ),
                  ),
                  crossFadeState: expanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 160),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MedBlock extends StatelessWidget {
  final Medicamento m;
  const _MedBlock({required this.m});

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Nombre
            Text(
              m.nombre,
              style: base.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 6),
            _kv("Dosis", m.dosis),
            _kv("Frecuencia", m.frecuencia),
            _kv("Duración", m.duracion),
            if (m.notas != null && m.notas!.trim().isNotEmpty)
              _kv("Notas", m.notas!),
          ],
        ),
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              k,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ),
          Expanded(child: Text(v)),
        ],
      ),
    );
  }
}

class _LoadingList extends StatelessWidget {
  const _LoadingList();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 3,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => _skeleton(),
    );
  }

  Widget _skeleton() {
    return Container(
      height: 92,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.receipt_long, size: 80, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              "Sin recetas por ahora",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 6),
            Text(
              "Cuando tu médico emita una receta,\naparecerá aquí automáticamente.",
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 80, color: Colors.grey),
            const SizedBox(height: 12),
            const Text(
              "No se pudo sincronizar",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text(
              "Revisa tu conexión o intenta de nuevo.",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text("Reintentar"),
            ),
          ],
        ),
      ),
    );
  }
}

/* ==================== Modelos ==================== */
class Receta {
  final String medico;
  final DateTime fecha;
  final String? pdfUrl;
  final String? indicacionesGenerales;
  final List<Medicamento> medicamentos;

  Receta({
    required this.medico,
    required this.fecha,
    required this.medicamentos,
    this.pdfUrl,
    this.indicacionesGenerales,
  });
}

class Medicamento {
  final String nombre;
  final String dosis; // p.ej. "1 tableta"
  final String frecuencia; // p.ej. "cada 12 h"
  final String duracion; // p.ej. "30 días"
  final String? notas;

  Medicamento({
    required this.nombre,
    required this.dosis,
    required this.frecuencia,
    required this.duracion,
    this.notas,
  });
}
