import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping_app/firebase_options.dart';
import 'package:shopping_app/map_screen.dart';
import 'package:shopping_app/route_names.dart';
import 'package:shopping_app/screens/add_student.dart';
import 'package:shopping_app/screens/auth/view/signup_screen.dart';
import 'package:shopping_app/screens/auth_user/jwt_screen.dart';
import 'package:shopping_app/screens/book/view/book_details.dart';
import 'package:shopping_app/screens/book/view/book_list_screen.dart';
import 'package:shopping_app/screens/bottom_bar.dart';
import 'package:shopping_app/screens/builders_widget.dart';
import 'package:shopping_app/screens/chart/chartgraph_screen.dart';
import 'package:shopping_app/screens/chat/view/chat_screen.dart';
import 'package:shopping_app/screens/chat/view/chat_list_screen.dart';
import 'package:shopping_app/screens/chat/view/new_chat_screen.dart';
import 'package:shopping_app/screens/count/cubit/count_cubit.dart';
import 'package:shopping_app/screens/count/view/count_screen.dart';
import 'package:shopping_app/screens/count2/bloc/count2_bloc.dart';
import 'package:shopping_app/screens/count2/view/count2_screen.dart';
import 'package:shopping_app/screens/cutom_nb_utils.dart';
import 'package:shopping_app/screens/getx_widgets.dart';
import 'package:shopping_app/screens/home_screen.dart';
import 'package:shopping_app/screens/auth/view/login_screen.dart';
import 'package:shopping_app/screens/image_picker/images_picker_screen.dart';
import 'package:shopping_app/screens/images/view/image_widgets.dart';
import 'package:shopping_app/screens/invoice/invoice_master_screen.dart';
import 'package:shopping_app/screens/invoice/items_screen.dart';
import 'package:shopping_app/screens/media/media_screen.dart';
import 'package:shopping_app/screens/post/post_details_screen.dart';
import 'package:shopping_app/screens/post/post_screen.dart';
import 'package:shopping_app/screens/qr_screen.dart';
import 'package:shopping_app/screens/realtime_db/view/RealTimeDb.dart';
import 'package:shopping_app/screens/splash_screen.dart';
import 'package:shopping_app/screens/student/view/employee_list_screen.dart';
import 'package:shopping_app/screens/student/view/firebase_realtime_lesson_screen.dart';
import 'package:shopping_app/screens/tab_bar.dart';
import 'package:shopping_app/screens/table_widgets.dart';
import 'package:shopping_app/screens/user_data_screen.dart';
import 'package:shopping_app/screens/user_list_screen.dart';
import 'package:shopping_app/services/initial_binding.dart';
import 'package:shopping_app/services/local_db_sf.dart';
import 'package:shopping_app/services/notification_service.dart';
import 'package:shopping_app/utils/local_db.dart';
import 'package:shopping_app/utils/pdf_screen.dart';
import 'package:sqflite/sqflite.dart';

import 'screens/multi_selection_screen.dart';
import 'screens/search_screen.dart';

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
            getPages: [
              GetPage(
                name: RouteNames.splash,
                page: () => const SplashScreen(),
              ),
              GetPage(
                name: RouteNames.chartNgraph,
                page: () => const ChartAndGraphScreen(),
              ),
              GetPage(
                name: RouteNames.nbUtils,
                page: () => const CutomNbUtils(),
              ),
              GetPage(name: RouteNames.media, page: () => const MediaScreen()),
              GetPage(name: RouteNames.jwt, page: () => const JwtScreen()),
              GetPage(
                name: RouteNames.postDetailsScreen,
                page: () => const PostDetailsScreen(),
              ),
              GetPage(
                name: RouteNames.count2,
                page: () => const Count2Screen(),
              ),
              GetPage(
                name: RouteNames.postSCreen,
                page: () => const PostScreen(),
              ),
              GetPage(
                name: RouteNames.bottomBar,
                page: () => const CustomBottombarScreen(),
              ),
              GetPage(name: RouteNames.pdf, page: () => const PdfScreen()),
              GetPage(
                name: RouteNames.tabBar,
                page: () => const CustomTabBarScreen(),
              ),
              GetPage(
                name: RouteNames.imagesPicker,
                page: () => const ImagesPickerScreen(),
              ),
              GetPage(
                name: RouteNames.invoice,
                page: () => const InvoiceMasterScreen(),
              ),
              GetPage(name: RouteNames.qrScreen, page: () => const QrScreen()),
              GetPage(
                name: RouteNames.itemlsit,
                page: () => const ItemListScreen(),
              ),
              GetPage(name: RouteNames.table, page: () => const TableWidgets()),
              GetPage(name: RouteNames.home, page: () => const HomeScreen()),
              GetPage(
                name: RouteNames.employeeScreen,
                page: () => EmployeeListScreen(),
              ),
              GetPage(
                name: RouteNames.addStudent,
                page: () => const AddStudentScreen(),
              ),
              GetPage(
                name: RouteNames.multiSelection,
                page: () => MultiSelectionScreen(),
              ),
              GetPage(
                name: RouteNames.search,
                page: () => const SearchScreen(),
              ),
              GetPage(
                name: RouteNames.count,
                page: () => const CounterScreen(),
              ),
              GetPage(
                name: RouteNames.userData,
                page: () => const UserDataScreen(),
              ),
              GetPage(
                name: RouteNames.userList,
                page: () => const UserListScreen(),
              ),
              GetPage(name: RouteNames.getxWidgets, page: () => GetXWidgets()),
              GetPage(
                name: RouteNames.booksScreen,
                page: () => BookListScreen(),
              ),
              GetPage(
                name: RouteNames.booksDetailsScreen,
                page: () => BookDetailsScreen(),
              ),
              GetPage(name: RouteNames.loginScreen, page: () => LoginScreen()),
              GetPage(name: RouteNames.signup, page: () => SignupScreen()),
              GetPage(name: RouteNames.builders, page: () => BuildersWidget()),
              GetPage(
                name: RouteNames.imageWidgets,
                page: () => ImageWidgets(),
              ),
              GetPage(
                name: RouteNames.chatList,
                page: () => const ChatUsersListScreen(),
              ),
              GetPage(
                name: RouteNames.newChat,
                page: () => const NewChatScreen(),
              ),
              GetPage(
                name: RouteNames.chatRoom,
                page: () => const ChatScreen(),
              ),
              GetPage(
                name: RouteNames.firebaseLesson,
                page: () => const FirebaseRealtimeLessonScreen(),
              ),

              GetPage(
                name: RouteNames.realtimeDb,
                page: () => const RealtimeDb(),
              ),
              GetPage(
                name: RouteNames.mapScreen,
                page: () => const MapScreen(),
              ),
              // New Chat Module
              GetPage(
                name: RouteNames.newChatModule,
                page: () => const NewChatScreen(),
              ),
              GetPage(
                name: RouteNames.userListChat,
                page: () => const ChatUsersListScreen(),
              ),
              GetPage(
                name: RouteNames.chatModuleScreen,
                page: () => const ChatScreen(),
              ),
            ],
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
