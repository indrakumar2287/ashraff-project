import 'package:get/get.dart';
import 'package:shopping_app/map_screen.dart';
import 'package:shopping_app/route_names.dart';
import 'package:shopping_app/screens/add_student.dart';
import 'package:shopping_app/screens/auth/view/login_screen.dart';
import 'package:shopping_app/screens/auth/view/signup_screen.dart';
import 'package:shopping_app/screens/auth_user/jwt_screen.dart';
import 'package:shopping_app/screens/book/view/book_details.dart';
import 'package:shopping_app/screens/book/view/book_list_screen.dart';
import 'package:shopping_app/screens/bottom_bar.dart';
import 'package:shopping_app/screens/builders_widget.dart';
import 'package:shopping_app/screens/chart/chartgraph_screen.dart';
import 'package:shopping_app/screens/chat/view/chat_list_screen.dart';
import 'package:shopping_app/screens/chat/view/chat_screen.dart';
import 'package:shopping_app/screens/chat/view/new_chat_screen.dart';
import 'package:shopping_app/screens/count/view/count_screen.dart';
import 'package:shopping_app/screens/count2/view/count2_screen.dart';
import 'package:shopping_app/screens/cutom_nb_utils.dart';
import 'package:shopping_app/screens/face_detection/face_detection_screen.dart';
import 'package:shopping_app/screens/face_detection/live_face_detection_screen.dart';
import 'package:shopping_app/screens/face_recognition/face_recognition_controller.dart';
import 'package:shopping_app/screens/face_recognition/face_recognition_screen.dart';
import 'package:shopping_app/screens/getx_widgets.dart';
import 'package:shopping_app/screens/home_screen.dart';
import 'package:shopping_app/screens/image_picker/images_picker_screen.dart';
import 'package:shopping_app/screens/images/view/image_widgets.dart';
import 'package:shopping_app/screens/invoice/invoice_master_screen.dart';
import 'package:shopping_app/screens/invoice/items_screen.dart';
import 'package:shopping_app/screens/media/media_screen.dart';
import 'package:shopping_app/screens/multi_selection_screen.dart';
import 'package:shopping_app/screens/post/post_details_screen.dart';
import 'package:shopping_app/screens/post/post_screen.dart';
import 'package:shopping_app/screens/qr_screen.dart';
import 'package:shopping_app/screens/realtime_db/view/RealTimeDb.dart';
import 'package:shopping_app/screens/search_screen.dart';
import 'package:shopping_app/screens/splash_screen.dart';
import 'package:shopping_app/screens/student/view/employee_list_screen.dart';
import 'package:shopping_app/screens/student/view/firebase_realtime_lesson_screen.dart';
import 'package:shopping_app/screens/tab_bar.dart';
import 'package:shopping_app/screens/table_widgets.dart';
import 'package:shopping_app/screens/user_data_screen.dart';
import 'package:shopping_app/screens/user_list_screen.dart';
import 'package:shopping_app/utils/pdf_screen.dart';

class AppPages {
  static final List<GetPage> pages = [
    GetPage(name: RouteNames.splash, page: () => const SplashScreen()),
    GetPage(
      name: RouteNames.chartNgraph,
      page: () => const ChartAndGraphScreen(),
    ),
    GetPage(name: RouteNames.nbUtils, page: () => const CutomNbUtils()),
    GetPage(name: RouteNames.media, page: () => const MediaScreen()),
    GetPage(
      name: RouteNames.faceDetection,
      page: () => const FaceDetectionScreen(),
    ),
    GetPage(
      name: RouteNames.liveFaceDetection,
      page: () => const LiveFaceDetectionScreen(),
    ),
    GetPage(
      name: RouteNames.faceRecognition,
      page: () => const FaceRecognitionScreen(),
      binding: BindingsBuilder(() {
        Get.put(FaceRecognitionController());
      }),
    ),
    GetPage(name: RouteNames.jwt, page: () => const JwtScreen()),
    GetPage(
      name: RouteNames.postDetailsScreen,
      page: () => const PostDetailsScreen(),
    ),
    GetPage(name: RouteNames.count2, page: () => const Count2Screen()),
    GetPage(name: RouteNames.postSCreen, page: () => const PostScreen()),
    GetPage(
      name: RouteNames.bottomBar,
      page: () => const CustomBottombarScreen(),
    ),
    GetPage(name: RouteNames.pdf, page: () => const PdfScreen()),
    GetPage(name: RouteNames.tabBar, page: () => const CustomTabBarScreen()),
    GetPage(
      name: RouteNames.imagesPicker,
      page: () => const ImagesPickerScreen(),
    ),
    GetPage(name: RouteNames.invoice, page: () => const InvoiceMasterScreen()),
    GetPage(name: RouteNames.qrScreen, page: () => const QrScreen()),
    GetPage(name: RouteNames.itemlsit, page: () => const ItemListScreen()),
    GetPage(name: RouteNames.table, page: () => const TableWidgets()),
    GetPage(name: RouteNames.home, page: () => const HomeScreen()),
    GetPage(name: RouteNames.employeeScreen, page: () => EmployeeListScreen()),
    GetPage(name: RouteNames.addStudent, page: () => const AddStudentScreen()),
    GetPage(
      name: RouteNames.multiSelection,
      page: () => MultiSelectionScreen(),
    ),
    GetPage(name: RouteNames.search, page: () => const SearchScreen()),
    GetPage(name: RouteNames.count, page: () => const CounterScreen()),
    GetPage(name: RouteNames.userData, page: () => const UserDataScreen()),
    GetPage(name: RouteNames.userList, page: () => const UserListScreen()),
    GetPage(name: RouteNames.getxWidgets, page: () => GetXWidgets()),
    GetPage(name: RouteNames.booksScreen, page: () => BookListScreen()),
    GetPage(
      name: RouteNames.booksDetailsScreen,
      page: () => BookDetailsScreen(),
    ),
    GetPage(name: RouteNames.loginScreen, page: () => LoginScreen()),
    GetPage(name: RouteNames.signup, page: () => SignupScreen()),
    GetPage(name: RouteNames.builders, page: () => BuildersWidget()),
    GetPage(name: RouteNames.imageWidgets, page: () => ImageWidgets()),
    GetPage(name: RouteNames.chatList, page: () => const ChatUsersListScreen()),
    GetPage(name: RouteNames.newChat, page: () => const NewChatScreen()),
    GetPage(name: RouteNames.chatRoom, page: () => const ChatScreen()),
    GetPage(
      name: RouteNames.firebaseLesson,
      page: () => const FirebaseRealtimeLessonScreen(),
    ),
    GetPage(name: RouteNames.realtimeDb, page: () => const RealtimeDb()),
    GetPage(name: RouteNames.mapScreen, page: () => const MapScreen()),
    GetPage(name: RouteNames.newChatModule, page: () => const NewChatScreen()),
    GetPage(
      name: RouteNames.userListChat,
      page: () => const ChatUsersListScreen(),
    ),
    GetPage(name: RouteNames.chatModuleScreen, page: () => const ChatScreen()),
  ];
}
