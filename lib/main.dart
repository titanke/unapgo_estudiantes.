import 'package:app_transportes_unap_estudiantes/students/viewmodels/home_view_model.dart';
import 'package:app_transportes_unap_estudiantes/students/viewmodels/map_view_model.dart';
import 'package:app_transportes_unap_estudiantes/students/viewmodels/routes_view_model.dart';
import 'package:app_transportes_unap_estudiantes/students/viewmodels/user_view_model.dart';
import 'package:app_transportes_unap_estudiantes/students/views/home_screen.dart';
import 'package:app_transportes_unap_estudiantes/students/views/on_boarding_screen.dart';
import 'package:app_transportes_unap_estudiantes/students/widgets/notification_permission_modal.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_map_tile_caching/flutter_map_tile_caching.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth/views/login_screen.dart';
import 'students/viewmodels/account_view_model.dart';
import 'students/viewmodels/settings_view_model.dart';
import 'services/firestore_service.dart';
import 'utils/theme.dart';

final FirebaseAuth _auth = FirebaseAuth.instance;
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();


Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
 await Firebase.initializeApp();
 print('Handling a background message: ${message.messageId}');

}

void main() async {
 WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
 FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

 await FMTCObjectBoxBackend().initialise();
 await FMTCStore('mapStore').manage.create();
 await Firebase.initializeApp();

 final fcm = FirebaseMessaging.instance;

 final settings = await fcm.requestPermission(
  alert: true,
  badge: true,
  sound: true,

 );

 FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

 final prefs = await SharedPreferences.getInstance();
 final hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;
 FlutterNativeSplash.remove();

  if (hasSeenOnboarding) {
    runApp(const MyApp());
  } else {
    runApp(const OnboardingApp());
  }

  WidgetsBinding.instance.addPostFrameCallback((_) async {
    final newSettings = await fcm.getNotificationSettings();
    if (newSettings.authorizationStatus == AuthorizationStatus.denied) {

      final context = navigatorKey.currentState!.context;
      showDialog(
        context: context,
        builder: (context) => const NotificationPermissionModal(),
      );
    }
  });

}

class MyApp extends StatelessWidget {

 const MyApp({super.key});
 void setupFCMListeners() {

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
   print('Got a message whilst in the foreground!');
   print('Message data: ${message.data}');
   if (message.notification != null) {
    print('Message also contained a notification: ${message.notification}');
   }

  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
   print('A new onMessageOpenedApp event was published!');
  });

 }



 @override

 Widget build(BuildContext context) {

  setupFCMListeners();


  final firestoreService = FirestoreService();

  return MultiProvider(

   providers: [

    StreamProvider<User?>(
     create: (_) => _auth.authStateChanges(),
     initialData: _auth.currentUser,
    ),

    ChangeNotifierProxyProvider<User?, HomeViewModel>(

     create: (_) => HomeViewModel(),
     update: (_, authUser, homeViewModel) {
      if (authUser == null) {
       homeViewModel!.reset();
      }
      return homeViewModel!;
     },
    ),    

    ChangeNotifierProxyProvider<User?, UserViewModel>(

     create: (_) => UserViewModel(firestoreService: firestoreService),
     update: (_, authUser, userViewModel) {
      if (authUser != null) {
       userViewModel!.init(authUser.uid);
      } else {
       userViewModel!.reset();
      }
      return userViewModel;
     },

    ),

    ChangeNotifierProxyProvider2<User?, UserViewModel, RoutesViewModel>(
     create: (_) => RoutesViewModel(firestoreService: firestoreService),
     update: (_, authUser, userViewModel, routesViewModel) {
      if (authUser != null) {
       routesViewModel!.init(authUser.uid);
       routesViewModel.updateUser(userViewModel.user);
      } else {
       routesViewModel!.reset();
      }
      return routesViewModel;
     },

    ),


    ChangeNotifierProxyProvider3<User?, RoutesViewModel, UserViewModel, MapViewModel>(
     create: (_) => MapViewModel(),
     update: (_, authUser, routesViewModel, userViewModel, mapViewModel) {
     
      if (authUser == null) {
       mapViewModel!.reset();
       return mapViewModel;
      }

      mapViewModel!.init();
      mapViewModel.updateData(
       allRoutes: routesViewModel.sortedAndFilteredRoutes,
       favoriteRoutes: userViewModel.user?.rutasFavoritas?.toSet() ?? {},
      );

      return mapViewModel;
     },
    ),


    ChangeNotifierProxyProvider2<User?, UserViewModel, SettingsViewModel>(
     create: (_) => SettingsViewModel(firestoreService: firestoreService),
     update: (_, authUser, userViewModel, settingsViewModel) {
      if (authUser != null) {
       settingsViewModel!.user = userViewModel.user;
       settingsViewModel.init(authUser.uid);
      } else {
       settingsViewModel!.reset();
      }
      return settingsViewModel;
     },
    ),
    /*
    ChangeNotifierProxyProvider2<User?, UserViewModel, AccountViewModel>(
      create: (_) => AccountViewModel(
        firestoreService: firestoreService,
      ),
      update: (_, authUser, userViewModel, accountViewModel) {
        // ⭐️ Agrega esta verificación adicional para evitar la inicialización con un valor nulo temporal
        if (authUser != null && accountViewModel != null && userViewModel.user != null) {
          // ⚠️ Solo inicializa si el usuario de autenticación Y el usuario del modelo de vista están disponibles
          if (accountViewModel.user == null || accountViewModel.user!.uid != userViewModel.user!.uid) {
            accountViewModel.init(authUser.uid);
            accountViewModel.user = userViewModel.user;
          }
        } else {
          // Resetea solo cuando el usuario de autenticación es definitivamente nulo
          accountViewModel?.reset();
        }
        return accountViewModel!;
      },
    ),*/
ChangeNotifierProxyProvider2<User?, UserViewModel, AccountViewModel>(
  create: (_) => AccountViewModel(firestoreService: firestoreService),
  update: (_, authUser, userViewModel, accountViewModel) {
    if (authUser != null && accountViewModel != null) {
      // Siempre sincronizamos el user con el UserViewModel
      final userFromStream = userViewModel.user;
      if (accountViewModel.user?.uid != userFromStream?.uid) {
      }
      accountViewModel.user = userFromStream;
      accountViewModel.init(authUser.uid); // sigue inicializando si necesitas
      //accountViewModel.notifyListeners();  // 🔑 reactivo
    } else {
      accountViewModel?.reset();
    }
    return accountViewModel!;
  },
),

   ],

   child: MaterialApp(
    navigatorKey: navigatorKey,
    title: 'App Transportes UNAP',
    theme: AppTheme.lightTheme,
    home: const AuthWrapper(),
    routes: {
     '/home': (context) => const HomeScreen(),
     '/login': (context) => const LoginScreen(),
    },

    debugShowCheckedModeBanner: false,
   ),
  );
 }
}

class OnboardingApp extends StatelessWidget {
  const OnboardingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App Transportes UNAP',
      theme: AppTheme.lightTheme,
      home: OnboardingScreen(
        onOnboardingComplete: () {
          // Una vez que el onboarding termine, lanza la app principal
          runApp(const MyApp());
        },
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _auth.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        final authUser = snapshot.data;
        if (authUser != null) {
          // Si el usuario está autenticado, esperamos a que los datos del UserViewModel estén listos.
          return const UserDataWrapper();
        } else {
          // Si no está autenticado, vamos directamente a la pantalla de login.
          return const LoginScreen();
        }
      },
    );
  } 
}

class UserDataWrapper extends StatelessWidget {
  const UserDataWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final userViewModel = Provider.of<UserViewModel>(context);

    if (userViewModel.user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    } else {
      return const HomeScreen();
    }
  }
}