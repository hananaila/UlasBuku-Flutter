import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'app/bindings/app_bindings.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_colors.dart';
import 'app/theme/app_theme.dart';

// Titik awal aplikasi dijalankan
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.white,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  runApp(const UlasBukuApp());
}

// Widget utama aplikasi yang mengatur tema dan routing GetX
class UlasBukuApp extends StatelessWidget {
  const UlasBukuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.splashBlue,
      child: GetMaterialApp(
        title: 'UlasBuku',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialBinding: InitialBinding(),
        initialRoute: AppRoutes.splash,
        getPages: AppPages.pages,
      ),
    );
  }
}
