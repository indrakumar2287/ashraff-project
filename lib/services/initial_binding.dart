


import 'package:get/get.dart';
import 'package:shopping_app/screens/auth_user/jwt_controller.dart';
import 'package:shopping_app/screens/chart/charts_graph_controller.dart';
import 'package:shopping_app/screens/image_picker/image_controller.dart';
import 'package:shopping_app/screens/media/media_controller.dart';
import 'package:shopping_app/screens/post/post_controller.dart';

class InitialBinding extends Bindings {


  @override
  void dependencies() {
    Get.put(ImagesController() , permanent: true) ; 
    Get.put(PostController(), permanent: true); 
    Get.put(MediaController(), permanent: true);
    Get.put(JwtController(), permanent: true); 
    Get.put(ChartsGraphController(), permanent: true); 
  }
  
}
