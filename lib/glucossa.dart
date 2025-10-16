import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class GlucosaPage extends StatefulWidget {
  const GlucosaPage({super.key});

  @override
  State<GlucosaPage> createState() => _GlucosaPageState();
}

class _GlucosaPageState extends State<GlucosaPage> {
  late Box _glucosaBox;
  List<Map<String, dynamic>> mediciones = [];

  @override
  void initState() {
    super.initState();
    _inicializarHive();
  }

  Future<void> _inicializarHive() async {
    await Hive.initFlutter();
    _glucosaBox = await Hive.openBox('glucosaBox');

    // Cargar mediciones guardadas
    final List<dynamic>? guardadas = _glucosaBox.get('mediciones')?.cast<Map>();
    if (guardadas != null) {
      setState(() {
        mediciones = guardadas.map((e) => Map<String, dynamic>.from(e)).toList();
      });
    }
  }

  void _guardarMediciones() {
    _glucosaBox.put('mediciones', mediciones);
  }

  void _agregarMedicion() {
    _mostrarDialogoMedicion();
  }

  void _mostrarDialogoMedicion({Map<String, dynamic>? registro, int? index}) {
    final glucosaController = TextEditingController(
        text: registro != null ? registro["glucosa"].toString() : "");
    final pesoController = TextEditingController(
        text: registro != null && registro["peso"] != null
            ? registro["peso"].toString()
            : "");

    String? errorGlucosa;
    String? errorPeso;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              title: Text(registro == null ? "Nueva Medición" : "Editar Medición",
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: glucosaController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Nivel de glucosa (mg/dL)",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      errorText: errorGlucosa,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: pesoController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Peso (kg, opcional)",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      errorText: errorPeso,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancelar"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    final glucosa = double.tryParse(glucosaController.text);
                    final peso = pesoController.text.isNotEmpty
                        ? double.tryParse(pesoController.text)
                        : null;

                    bool hayError = false;

                    if (glucosa == null || glucosa < 0) {
                      setStateDialog(() {
                        errorGlucosa = "No se aceptan valores negativos";
                      });
                      hayError = true;
                    } else {
                      setStateDialog(() {
                        errorGlucosa = null;
                      });
                    }

                    if (peso != null && peso < 0) {
                      setStateDialog(() {
                        errorPeso = "No se aceptan valores negativos";
                      });
                      hayError = true;
                    } else {
                      setStateDialog(() {
                        errorPeso = null;
                      });
                    }

                    if (!hayError) {
                      setState(() {
                        final nuevoRegistro = {
                          "glucosa": glucosa,
                          "peso": peso,
                          "fecha": DateTime.now(),
                        };
                        if (index != null) {
                          mediciones[index] = nuevoRegistro;
                        } else {
                          mediciones.add(nuevoRegistro);
                        }

                        // Guardar localmente
                        _guardarMediciones();
                      });
                      Navigator.pop(context);
                    }
                  },
                  child: const Text("Guardar"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _formatearFecha(DateTime fecha) {
    int hour = fecha.hour;
    String ampm = hour >= 12 ? "PM" : "AM";
    hour = hour % 12 == 0 ? 12 : hour % 12;
    String minuto = fecha.minute.toString().padLeft(2, '0');
    return "${fecha.day.toString().padLeft(2, '0')}/"
        "${fecha.month.toString().padLeft(2, '0')}/"
        "${fecha.year} – $hour:$minuto $ampm";
  }

  Future<bool> _confirmarEdicion() async {
    bool primera = await showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Atención"),
            content: const Text("Estás a punto de modificar la información."),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text("Cancelar")),
              TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text("Continuar")),
            ],
          );
        });
    if (!primera) return false;

    bool segunda = await showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Confirmación"),
            content: const Text("Esta acción cambiará el registro. ¿Deseas continuar?"),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text("Cancelar")),
              TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text("Continuar")),
            ],
          );
        });

    return segunda;
  }

  @override
  Widget build(BuildContext context) {
    String fechaFormateada = mediciones.isNotEmpty
        ? _formatearFecha(mediciones.last["fecha"])
        : "Sin registro";

    return Scaffold(
      body: Stack(
        children: [
          ClipPath(
            clipper: WaveClipper(),
            child: Container(
              height: 90,
              color: const Color.fromARGB(255, 255, 82, 82),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 30),
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/menuPaciente');
                      },
                    ),
                  ),
                  Center(
                    child: Text(
                      "Glucosa",
                      style: const TextStyle(
                          color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: const Icon(Icons.water_drop, color: Colors.white, size: 30),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding:
                const EdgeInsets.only(top: 85, left: 16, right: 16, bottom: 16),
            child: Column(
              children: [
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 3,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color.fromARGB(255, 207, 65, 65),
                          Color.fromARGB(255, 36, 164, 187)
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          mediciones.isNotEmpty
                              ? "Última glucosa: ${mediciones.last["glucosa"].toStringAsFixed(1)} mg/dL"
                              : "Aún no hay mediciones",
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          mediciones.isNotEmpty
                              ? "Peso: ${mediciones.last["peso"] != null ? mediciones.last["peso"].toStringAsFixed(1) + " kg" : "—"}"
                              : "",
                          style: const TextStyle(
                              fontSize: 14, color: Colors.white70),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Fecha y hora: $fechaFormateada",
                          style: const TextStyle(
                              fontSize: 14, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: mediciones.isEmpty
                      ? const Center(child: Text("Sin historial aún"))
                      : ListView.builder(
                          itemCount: mediciones.length,
                          itemBuilder: (context, index) {
                            final m = mediciones[index];
                            return Card(
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              margin:
                                  const EdgeInsets.symmetric(vertical: 6),
                              elevation: 2,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color.fromARGB(255, 49, 160, 204),
                                      Color.fromARGB(255, 255, 82, 82)
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ListTile(
                                  contentPadding:
                                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  title: Text(
                                      "Glucosa: ${m["glucosa"].toStringAsFixed(1)} mg/dL",
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white)),
                                  subtitle: Text(
                                    "Peso: ${m["peso"] != null ? m["peso"].toStringAsFixed(1) + " kg" : "—"}",
                                    style:
                                        const TextStyle(color: Colors.white70),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.calendar_today,
                                            color: Colors.white),
                                        onPressed: () {
                                          showDialog(
                                            context: context,
                                            builder: (context) {
                                              return AlertDialog(
                                                shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(15)),
                                                title: const Text("Fecha y Hora"),
                                                content: Text(
                                                    _formatearFecha(m["fecha"]),
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold)),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(context),
                                                    child:
                                                        const Text("Cerrar"),
                                                  ),
                                                ],
                                              );
                                            },
                                          );
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.edit,
                                            color: Colors.white),
                                        onPressed: () async {
                                          bool continuar =
                                              await _confirmarEdicion();
                                          if (continuar) {
                                            _mostrarDialogoMedicion(
                                                registro: m, index: index);
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        height: 85,
        decoration: BoxDecoration(
          color: Colors.blueAccent,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Center(
          child: IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Colors.white, size: 60),
            onPressed: _agregarMedicion,
          ),
        ),
      ),
    );
  }
}

class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 5);
    path.quadraticBezierTo(
        size.width / 4, size.height - 15, size.width / 2, size.height - 5);
    path.quadraticBezierTo(
        3 * size.width / 4, size.height + 5, size.width, size.height - 5);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
