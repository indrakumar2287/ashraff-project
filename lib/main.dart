import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:shopping_app/firebase_options.dart';
import 'package:shopping_app/route_names.dart';
import 'package:shopping_app/screens/count/cubit/count_cubit.dart';
import 'package:shopping_app/screens/count2/bloc/count2_bloc.dart';
import 'package:shopping_app/services/app_pages.dart';
import 'package:shopping_app/services/initial_binding.dart';
import 'package:shopping_app/services/local_db_sf.dart';
import 'package:shopping_app/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Get a location using getDatabasesPath
  // await DatabaseHelper().getDataBase() ;

  await dotenv.load(fileName: ".env");

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  prefs = await SharedPreferences.getInstance();

  if (Platform.isAndroid) {
    await NotificationService.init();
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => Count2Bloc(),
      child: BlocProvider(
        create: (context) => CountCubit(),
        child: RestartAppWidget(
          child: GetMaterialApp(
            title: 'Flutter Demo',
            initialRoute: RouteNames.splash,
            initialBinding: InitialBinding(),
            getPages: AppPages.pages,
            theme: ThemeData(
              // colorScheme: .fromSeed(seedColor: Colors.deepPurple),
              cardColor: Colors.blue,
            ),
            // darkTheme: ,
            debugShowCheckedModeBanner: false,
            // home: GetXWidgets() ,
            // home: HomeScreen(email: "") ,
            // home: const MyHomePage(title: 'Flutter Demo Home Page'),
          ),
        ),
      ),
    );
  }
}
