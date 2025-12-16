// lib/widgets/notification_permission_modal.dart

import 'package:app_transportes_unap_estudiantes/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:app_settings/app_settings.dart'; 

class NotificationPermissionModal extends StatefulWidget {
  const NotificationPermissionModal({super.key});

  @override
  _NotificationPermissionModalState createState() => _NotificationPermissionModalState();
}

class _NotificationPermissionModalState extends State<NotificationPermissionModal> {
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false, // Evita que el usuario cierre el modal con el botón de atrás
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.notifications_active, color: AppTheme.primaryColor, size: 60),
              const SizedBox(height: 20),
              const Text(
                'Permiso de Notificaciones',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                'Esta aplicación necesita tu permiso para enviarte notificaciones sobre tus buses favoritos. Por favor, actívalas en la configuración de la aplicación.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  AppSettings.openAppSettings(type: AppSettingsType.notification);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Ir a Configuración', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}