import 'package:app_transportes_unap_estudiantes/students/viewmodels/routes_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Asegúrate de importar esto
import '../widgets/terms_and_conditions_modal.dart';

class TermsAndConditionsGate extends StatefulWidget {
  const TermsAndConditionsGate({super.key});

  @override
  State<TermsAndConditionsGate> createState() => _TermsAndConditionsGateState();
}

class _TermsAndConditionsGateState extends State<TermsAndConditionsGate> {
  bool _modalShown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    final routesViewModel = context.read<RoutesViewModel>();
    final user = context.read<User?>();


    if (!_modalShown && !routesViewModel.terminosAceptados && user != null) {
      _modalShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showModalBottomSheet(
          enableDrag: false,
          isDismissible: false,
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (ctx) {
            return TermsAndConditionsModal(
              onAccepted: () async {
                await routesViewModel.acceptTermsAndConditions();
              },
            );
          },
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Este widget no tiene UI propia, es solo para la lógica.
    return const SizedBox.shrink(); 
  }
}