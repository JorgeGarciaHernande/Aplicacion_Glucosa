import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SolicitarCitaPage extends StatefulWidget {
  const SolicitarCitaPage({super.key});

  @override
  State<SolicitarCitaPage> createState() => _SolicitarCitaPageState();
}

class _SolicitarCitaPageState extends State<SolicitarCitaPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _motivoController = TextEditingController();
  DateTime? _fechaSeleccionada;
  TimeOfDay? _horaSeleccionada;
  bool _enviando = false;

  Future<void> _seleccionarFecha() async {
    final DateTime? fecha = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      locale: const Locale('es', 'ES'),
    );
    if (fecha != null) {
      setState(() => _fechaSeleccionada = fecha);
    }
  }

  // ─────────── CAMBIO PRINCIPAL: showTimePicker FORZANDO 12H ───────────
  Future<void> _seleccionarHora() async {
    final TimeOfDay? hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (BuildContext context, Widget? child) {
        // Forzamos locale en el diálogo a en_US (usa formato 12h)
        // y forzamos MediaQuery a not usar 24h.
        return Localizations.override(
          context: context,
          locale: const Locale('en', 'US'),
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
            child: child!,
          ),
        );
      },
    );

    if (hora != null) {
      setState(() => _horaSeleccionada = hora);
    }
  }

  // Helper para mostrar la hora en formato 12h con AM/PM (ej: 09:30 AM)
  String _formatHora12(TimeOfDay tod) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, tod.hour, tod.minute);
    // 'hh' -> 01..12, 'a' -> AM/PM
    return DateFormat('hh:mm a', 'en_US').format(dt);
  }
  // ────────────────────────────────────────────────────────────────────

  void _solicitarCita() async {
    if (_formKey.currentState!.validate() &&
        _fechaSeleccionada != null &&
        _horaSeleccionada != null) {
      setState(() => _enviando = true);

      await Future.delayed(const Duration(seconds: 2));

      setState(() => _enviando = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Cita solicitada correctamente.'),
          backgroundColor: Colors.green,
        ),
      );

      _motivoController.clear();
      _fechaSeleccionada = null;
      _horaSeleccionada = null;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Completa todos los campos antes de continuar.'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Solicitar Cita Médica",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.teal.shade400,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              Text(
                "Rellena los datos para solicitar tu cita médica.",
                style: tema.textTheme.titleMedium!
                    .copyWith(color: Colors.grey.shade700),
              ),
              const SizedBox(height: 25),

              // Fecha
              GestureDetector(
                onTap: _seleccionarFecha,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.teal.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, color: Colors.teal),
                      const SizedBox(width: 10),
                      Text(
                        _fechaSeleccionada == null
                            ? "Seleccionar fecha"
                            : DateFormat('dd/MM/yyyy')
                                .format(_fechaSeleccionada!),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Hora (usa nuestro formateo 12h con AM/PM)
              GestureDetector(
                onTap: _seleccionarHora,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.teal.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.access_time, color: Colors.teal),
                      const SizedBox(width: 10),
                      Text(
                        _horaSeleccionada == null
                            ? "Seleccionar hora"
                            : _formatHora12(_horaSeleccionada!),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Motivo
              TextFormField(
                controller: _motivoController,
                decoration: InputDecoration(
                  labelText: "Motivo de la cita",
                  prefixIcon: const Icon(Icons.note_alt_rounded),
                  filled: true,
                  fillColor: Colors.teal.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (valor) =>
                    valor == null || valor.isEmpty ? "Ingrese un motivo" : null,
                maxLines: 3,
              ),
              const SizedBox(height: 30),

              // Botón
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _enviando ? null : _solicitarCita,
                  icon: _enviando
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.send_rounded),
                  label: Text(
                    _enviando ? "Enviando..." : "Solicitar Cita",
                    style: const TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal.shade400,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 3,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Center(
                child: Text(
                  "si te mueres nosostros ganamos",
                  style: TextStyle(
                      fontStyle: FontStyle.italic,
                      color: Colors.grey.shade600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
