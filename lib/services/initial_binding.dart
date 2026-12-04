


import 'package:get/get.dart';
import 'package:shopping_app/screens/image_picker/image_controller.dart';

class InitialBinding extends Bindings {


  @override
  void dependencies() {
    Get.put(ImagesController() , permanent: true) ; 
  }
  
}
