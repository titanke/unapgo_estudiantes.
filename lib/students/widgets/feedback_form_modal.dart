import 'package:app_transportes_unap_estudiantes/students/models/feedback_models.dart';
import 'package:app_transportes_unap_estudiantes/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';

class FeedbackFormModal extends StatefulWidget {
  const FeedbackFormModal({Key? key}) : super(key: key);

  @override
  _FeedbackFormModalState createState() => _FeedbackFormModalState();
}

class _FeedbackFormModalState extends State<FeedbackFormModal> {
  int _currentStep = 1;
  final _formKey = GlobalKey<FormState>();
  final _sugerenciaFormKey = GlobalKey<FormState>();
  
  final TextEditingController _sugerenciaController = TextEditingController();
  final TextEditingController _tiempoEsperaController = TextEditingController();

  // ESTADO MODIFICADO: Ahora guardamos la etiqueta de la respuesta (String)
  String? _accesoInformacionLabel;
  String? _respetoParaderosLabel;
  String? _satisfaccionHorariosLabel;

  // Estado para manejar el mensaje de error de validación en el paso 2 (Likert)
  String? _likertError; 

  // Función para enviar los datos a Firestore usando el modelo
  Future<void> _submitFeedback() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Validación Final (Verificando que los labels no sean nulos)
    final int? tiempoEspera = int.tryParse(_tiempoEsperaController.text);
    if (tiempoEspera == null || _accesoInformacionLabel == null || _respetoParaderosLabel == null || _satisfaccionHorariosLabel == null) {
      // Usamos SnackBar como mecanismo de fallback si se saltan pasos o hay un error inesperado.
      ScaffoldMessenger.of(context).showSnackBar(
         const SnackBar(content: Text('Por favor, completa todos los campos de la encuesta.')),
      );
      return;
    }

    final feedback = FeedbackModel(
      id: '',
      tiempoEspera: tiempoEspera,
      sugerencias: _sugerenciaController.text,
      fechaEnvio: DateTime.now(), // Firestore usará serverTimestamp()
      usuarioId: user.uid,
      // ASIGNACIÓN MODIFICADA: Ahora se envían los labels (String)
      accesoInformacion: _accesoInformacionLabel!,
      respetoParaderos: _respetoParaderosLabel!,
      satisfaccionHorarios: _satisfaccionHorariosLabel!,
    );

    try {
      await FirebaseFirestore.instance.collection('feedback').add(feedback.toFirestore());
      
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gracias por tu feedback y por completar la encuesta.')),
        );
      }
    } catch (e) {
      print("Error al enviar feedback: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al enviar la encuesta. Intenta de nuevo.')),
        );
      }
    }
  }

  void _changeStep(int step) {
    if (_currentStep != step) {
      // Oculta el teclado antes de cambiar de paso
      FocusScope.of(context).unfocus();
      setState(() {
        _currentStep = step;
      });
    }
  }

  @override
  void dispose() {
    _sugerenciaController.dispose();
    _tiempoEsperaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.only(
          bottom: 10,
          left: 16.0,
          right: 16.0,
          top: 12.0,
        ),    
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Encuesta de Satisfacción",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),          
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                _buildStepIndicator(),
                if (_currentStep == 1)
                  _buildTiempoEsperaStep(),
                if (_currentStep == 2)
                  _buildLikertQuestionsStep(), // Nuevo paso 2
                if (_currentStep == 3) // Anterior paso 2, ahora paso 3
                  _buildSugerenciasStep(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============== WIDGETS DE PASOS ==============

  Widget _buildTiempoEsperaStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          "Paso 1: Tiempo de Espera",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),     
          ),
        const SizedBox(height: 8),
        const Text("Luego de haber usado el aplicativo, ¿Cuánto tiempo te toma normalmente conseguir un bus? (minutos)",
          style: TextStyle(
            fontSize: 14,
          ), 
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _tiempoEsperaController,
          keyboardType: TextInputType.number,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly // Solo acepta dígitos
          ],
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: "Ej. 8",
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Por favor ingresa un número';
            }
            return null;
          },
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancelar'),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () async {
                // Se valida el formulario global (donde está el TextFormField)
                if (_formKey.currentState!.validate()) {
                  _changeStep(2); // Avanzar al paso 2
                }
              },
              child: const Text('Continuar'),
            )
          ],
        ),
      ],
    );
  }
  
  // Nuevo Widget para el Paso 2: Preguntas Likert
  Widget _buildLikertQuestionsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          "Paso 2: Evaluación del Servicio",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          "Luego de usar el aplicativo, por favor evalúa los siguientes aspectos del servicio:",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        // Pregunta 1: Acceso a la información
        _buildLikertQuestion(
          question: "¿Qué tan fácil o difícil le resulta actualmente obtener información sobre paraderos y rutas del servicio de transporte?",
          currentValue: _accesoInformacionLabel,
          // Se actualiza el estado con la etiqueta (String)
          onChanged: (value) => setState(() => _accesoInformacionLabel = value),
          labels: const ["Muy Difícil", "Difícil", "Neutro", "Fácil", "Muy Fácil"],
        ),
        const Divider(),

        // Pregunta 2: Respeto de Paraderos
        _buildLikertQuestion(
          question: "Indique su nivel de acuerdo con la siguiente afirmación: \"Los buses respetan consistentemente los paraderos establecidos en las rutas.\"",
          currentValue: _respetoParaderosLabel,
          // Se actualiza el estado con la etiqueta (String)
          onChanged: (value) => setState(() => _respetoParaderosLabel = value),
          labels: const ["Totalmente en desacuerdo", "En desacuerdo", "Neutral", "De acuerdo", "Totalmente de acuerdo"],
        ),
        const Divider(),

        // Pregunta 3: Cumplimiento de Horarios
        _buildLikertQuestion(
          question: "¿Qué tan satisfecho(a) se encuentra con el cumplimiento de los horarios establecidos para el servicio de transporte?",
          currentValue: _satisfaccionHorariosLabel,
          // Se actualiza el estado con la etiqueta (String)
          onChanged: (value) => setState(() => _satisfaccionHorariosLabel = value),
          labels: const ["Muy Insatisfecho", "Insatisfecho", "Neutro", "Satisfecho", "Muy Satisfecho"],
        ),
        const SizedBox(height: 24),

        // Mensaje de error visible dentro del modal
        if (_likertError != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Text(
              _likertError!,
              style: const TextStyle(color: Colors.red, fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),

        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () => _changeStep(1),
              child: const Text('Atrás'),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () async {
                // Validación usando los nuevos campos de String
                if (_accesoInformacionLabel != null && _respetoParaderosLabel != null && _satisfaccionHorariosLabel != null) {
                  setState(() {
                    _likertError = null; // Limpiar error
                  });
                  _changeStep(3); // Avanzar al paso 3 (Sugerencias)
                } else {
                  setState(() {
                    // Mostrar error en el modal
                    _likertError = 'Por favor, selecciona una opción para cada pregunta de evaluación.';
                  });
                }
              },
              child: const Text('Continuar'),
            )
          ],
        ),
      ],
    );
  }

  // Widget de construcción para una pregunta Likert
  Widget _buildLikertQuestion({
    required String question,
    // El valor actual ahora es un String (la etiqueta)
    required String? currentValue,
    // La función onChanged ahora devuelve un String (la etiqueta)
    required ValueChanged<String?> onChanged,
    required List<String> labels,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          // Usamos Wrap para que los chips se ajusten a la pantalla sin overflow
          Wrap(
            spacing: 8.0, // Espacio horizontal entre chips
            runSpacing: 4.0, // Espacio vertical entre líneas (si se envuelven)
            children: List.generate(5, (index) {
              // El score ya no es necesario para guardar, pero lo mantenemos para referencia
              // final score = index + 1;
              final label = labels[index]; // Esta es la cadena de texto que queremos guardar
              final isActive = currentValue == label; // Compara la selección con la etiqueta

              return ChoiceChip(
                label: Text(
                  label,
                  style: TextStyle(
                    color: isActive ? Colors.white : AppTheme.primaryColor,
                    fontSize: 12,
                  ),
                ),
                selected: isActive,
                selectedColor: AppTheme.primaryColor,
                onSelected: (selected) {
                  // Si está seleccionado, pasamos la etiqueta (label); si se deselecciona, pasamos null.
                  onChanged(selected ? label : null);
                },
                backgroundColor: Colors.grey[200],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSugerenciasStep() {
    return Form(
      key: _sugerenciaFormKey, 
      child: 
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            "Paso 3: Sugerencias y Mejoras",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),     
          ),
          const SizedBox(height: 8),
          const Text("Comparte tus ideas para mejorar el aplicativo",
            style: TextStyle(
              fontSize: 14,
            ), 
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _sugerenciaController,
            maxLines: 5,
            validator: (value) {
              if (value == null || value.isEmpty) {
                // La sugerencia es opcional.
              }
              return null;
            },
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: "Escribe tu sugerencia aquí (Opcional)...",
            ),
          ),
          const SizedBox(height: 24),
    
            Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => _changeStep(2),
                    child: const Text('Atrás'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () async {
                      // Se asume que la validación crucial se hizo en el paso 2
                      _submitFeedback();
                    },
                    child: const Text('Finalizar'),
                  )

                ],
              ),
        ],
      )
    
    );

  }

  // ============== WIDGETS DE NAVEGACIÓN ==============

  Widget _buildStepIndicator() {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          _buildStepCircle(1, _currentStep == 1 || _currentStep > 1),
          _buildStepLine(),
          _buildStepCircle(2, _currentStep == 2 || _currentStep > 2),
          _buildStepLine(),
          _buildStepCircle(3, _currentStep == 3),
        ],
      ),
    );
  }

  Widget _buildStepCircle(int stepNumber, bool isActive) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: isActive ? AppTheme.primaryColor : Colors.grey[300],
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '$stepNumber',
          style: TextStyle(
            color: isActive ? Colors.white : Colors.black,
            fontSize: 14, 
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildStepLine() {
    return Container(
      width: 40,
      height: 2,
      color: Colors.grey[400],
    );
  }
}