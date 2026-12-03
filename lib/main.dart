import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controllers/film_controller.dart';
import 'pages/home_page.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'MyMovieList',
      initialBinding: BindingsBuilder(() {
        Get.put(FilmController());
      }),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF285B60)),
      ),
      home: const HomePage(),
    );
  }
}
