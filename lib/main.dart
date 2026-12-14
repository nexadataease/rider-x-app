import 'package:dipsatch/controller/appController.dart';
import 'package:dipsatch/controller/themeController.dart';
import 'package:dipsatch/screen/splash_screen.dart';
import 'package:dipsatch/services/utilservice.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:get/get_navigation/src/routes/transitions_type.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

void main() async{
  final appController = Get.put(AppController());
  await appController.loadToken();
  runApp(const MyApp());
  UtilService.getSavedData();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // final appController = Get.put(AppController());

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final themeController = Get.put(ThemeController());

    return Obx(() {
      
      return GetMaterialApp(
          title: 'NexaRiderX',
          theme: ThemeData(),
          
          darkTheme: ThemeData.dark(),
          themeMode: themeController.isDarkMode.value
              ? ThemeMode.dark
              : ThemeMode.light,
         
          debugShowCheckedModeBanner: false,
          transitionDuration: const Duration(milliseconds: 500),
          defaultTransition: Transition.rightToLeftWithFade,
          home: const SplashScreen());
    });
  }
}

class MyBehavior extends ScrollBehavior {
  Widget buildViewportChrome(
      BuildContext context, Widget child, AxisDirection axisDirection) {
    return child;
  }
}




