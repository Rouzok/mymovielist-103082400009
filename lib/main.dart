import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controllers/film_controller.dart';
import 'pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    if (kDebugMode && const bool.fromEnvironment('FIRESTORE_EMULATOR')) {
      final local = await Firebase.initializeApp(
        name: 'emulator',
        options: Firebase.app().options,
      );
      final db = FirebaseFirestore.instanceFor(app: local);
      db.settings = const Settings(persistenceEnabled: false);
      db.useFirestoreEmulator('10.0.2.2', 8182);
      await FirebaseAuth.instanceFor(app: local)
          .useAuthEmulator('10.0.2.2', 9099);
    }
  } catch (error) {
    debugPrint('Firebase gagal dimulai: $error');
  }
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'MyMovieList',
      initialBinding: BindingsBuilder(() {
        Get.put(FilmController()..muatFilm());
      }),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF285B60)),
      ),
      home: const HomePage(),
    );
  }
}
