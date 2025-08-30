import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';

import 'package:springr/utils/routes.dart';
import 'package:springr/providers/profile_provider.dart';
import 'package:springr/providers/password_provider.dart';

late List<CameraDescription> cameras;
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); //Add this

   try {
    cameras = await availableCameras();
  } on CameraException catch (e) {
    print(' 😭😭 Error initializing cameras: ${e.code}, ${e.description}');
    cameras = []; // Gán một danh sách rỗng để tránh lỗi crash
  }

  runApp(const MyApp());
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.transparent, // Make the navigation bar transparent
      statusBarColor: Colors.transparent, // Make the status bar transparent
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) => MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => PasswordProvider()),
           ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ],
        child: MaterialApp(
          title: 'NatureX',
          debugShowCheckedModeBanner: false,
          initialRoute: RouteGenerator.splashPage,
          onGenerateRoute: RouteGenerator.generateRoute,
        ),
      ),
    );
  }
}
