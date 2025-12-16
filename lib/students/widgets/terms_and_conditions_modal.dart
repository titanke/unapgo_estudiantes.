// lib/students/widgets/terms_and_conditions_modal.dart

import 'package:app_transportes_unap_estudiantes/utils/theme.dart';
import 'package:flutter/material.dart';

class TermsAndConditionsModal extends StatefulWidget {
  final VoidCallback onAccepted;

  const TermsAndConditionsModal({super.key, required this.onAccepted});

  @override
  _TermsAndConditionsModalState createState() => _TermsAndConditionsModalState();
}

class _TermsAndConditionsModalState extends State<TermsAndConditionsModal> {
  bool _hasAccepted = false;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.5,
        padding: const EdgeInsets.all(16.0),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Términos y condiciones',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),

              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '1. Confidencialidad y Uso de Datos para Investigación',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Estimado usuario, la información generada durante el uso de este aplicativo será empleada de manera exclusiva y confidencial para fines de un proyecto de investigación de Tesis. Su colaboración es invaluable para el estudio. Es fundamental que sepa que todos sus datos se encuentran debidamente cifrados, garantizando su total seguridad y privacidad al aceptar estos términos.',
                      style: const TextStyle(fontSize: 14), // Un tamaño de fuente estándar para el cuerpo
                    ),

                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Checkbox(
                  value: _hasAccepted,
                  onChanged: (bool? newValue) {
                    setState(() {
                      _hasAccepted = newValue ?? false;
                    });
                  },
                ),
                const Text('He leído y acepto los términos y condiciones'),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: _hasAccepted ? () {
                    Navigator.of(context).pop();
                    widget.onAccepted();
                  } : null,
                  child: const Text('Aceptar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}