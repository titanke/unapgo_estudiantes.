import 'package:app_transportes_unap_estudiantes/auth/views/login_screen.dart';
import 'package:app_transportes_unap_estudiantes/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gif_view/gif_view.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback ?onOnboardingComplete;
  final bool isReviewMode;

  const OnboardingScreen({
    super.key,
    this.onOnboardingComplete,
    this.isReviewMode = false,
  }) : assert(isReviewMode || onOnboardingComplete != null,
             'onOnboardingComplete debe ser provisto si no se está en modo revisión');

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late GifController _gifController;
  late GifController _gif2Controller;

  final List<String> _gifAssets = [
    'assets/tuto/tuto_bus.gif',
    'assets/tuto/noti_paradero.gif',
  ];

  @override
  void initState() {
    super.initState();
    _gifController = GifController();
    _gif2Controller = GifController();
    
    _preloadGifs();
    
    FlutterNativeSplash.remove();
  }

  // ⭐️ Función para precargar los GIFs
  Future<void> _preloadGifs() async {
    for (String assetPath in _gifAssets) {
      GifView.asset(
        assetPath,
      );
    }
  }

  @override
  void dispose() {
    _gifController.dispose();
    _gif2Controller.dispose();
    super.dispose();
  }

  void _onIntroEnd(BuildContext context) async {
    if (widget.isReviewMode) {
      Navigator.of(context).pop();
    } else {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('hasSeenOnboarding', true);
      widget.onOnboardingComplete!();
    }
  }

  Widget _buildImage(String assetName) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24.0),
      child: Image.asset('assets/tuto/$assetName', width: 250.0),
    );
  }

  Widget _buildGif(String assetName, GifController controller) {
    return SizedBox(
      width: 300,
      height: 495, 
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24.0),
        child: GifView.asset(

          'assets/tuto/$assetName',
          controller: controller,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const titleStyle =
        TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold, color: Colors.white);
    const bodyStyle = TextStyle(fontSize: 16.0, color: Colors.white);

    return IntroductionScreen(
      globalBackgroundColor: AppTheme.primaryColor,
      pages: [
        PageViewModel(
          titleWidget: const SizedBox.shrink(),
          bodyWidget: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 150),
              _buildImage("icon.png"),
              const SizedBox(height: 40),
              const Text("Bienvenido a UNAP GO", style: titleStyle, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              const Text("Tu app de transporte universitario, siempre contigo.",
                  style: bodyStyle, textAlign: TextAlign.center),
            ],
          ),
        ),
        PageViewModel(
          titleWidget: const SizedBox.shrink(),
          bodyWidget: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 8),
              _buildGif("tuto_bus.gif", _gifController),
              const SizedBox(height: 45),
              const Text("Rutas en Tiempo Real", style: titleStyle, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              const Text("Sigue la ubicación de los buses y no vuelvas a esperar de más.",
                  style: bodyStyle, textAlign: TextAlign.center),
            ],
          ),
        ),
        PageViewModel(
          titleWidget: const SizedBox.shrink(),
          bodyWidget: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 8),
              _buildGif("noti_paradero.gif", _gif2Controller),
              const SizedBox(height: 45),
              const Text(
                "Notificaciones de llegada de bus",
                style: titleStyle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                "Selecciona un paradero para recibir una notificación cuando un bus se aproxime.",
                style: bodyStyle,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        PageViewModel(
          titleWidget: const SizedBox.shrink(),
          bodyWidget: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildImage("rutas.png"),
              const SizedBox(height: 40),
              const Text("Gestiona rutas y horarios", style: titleStyle, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              const Text(
                  "Consulta todas las rutas, paraderos y selecciona tus favoritos para un acceso rápido.",
                  style: bodyStyle,
                  textAlign: TextAlign.center),
            ],
          ),
        ),
        PageViewModel(
          titleWidget: const SizedBox.shrink(),
          bodyWidget: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 250),
              Image.asset(
                'assets/tuto/like.png',
                width: 110,
                height: 110,
                color: Colors.white,
              ),
              const SizedBox(height: 40),
              const Text("Todo Listo", style: titleStyle, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              const Text("¡Comencemos el viaje!", style: bodyStyle, textAlign: TextAlign.center),
              const SizedBox(height: 40),
              if (!widget.isReviewMode)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  onPressed: () async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool('hasSeenOnboarding', true);
                    widget.onOnboardingComplete?.call();
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                  child: const Text(
                    "Registrate o inicia sesión",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
      ],

      onDone: () => _onIntroEnd(context),
      onSkip: () => _onIntroEnd(context),
      showSkipButton: widget.isReviewMode,
      skip: const Text('Omitir',
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
      next: const Icon(Icons.arrow_forward, color: Colors.white),
      done: const Text('Hecho',
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
      dotsDecorator: DotsDecorator(
        spacing: const EdgeInsets.symmetric(horizontal: 3.0),
        size: const Size(10.0, 10.0),
        color: Colors.white.withOpacity(0.5),
        activeColor: Colors.white,
        activeSize: const Size(20.0, 10.0),
        activeShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25.0),
        ),
      ),
      controlsPadding: const EdgeInsets.all(16),
    );
  }
}