import 'package:eventhub/views/bottomNavigationBar.dart';
import 'package:eventhub/views/splash.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Event Hub',
      home: const SplashScreen(),
      getPages: [
        GetPage(
          name: '/Bottomnavigationbar',
          page: () => Bottomnavigationbar(),
        ),
      ],
    );
  }
}
