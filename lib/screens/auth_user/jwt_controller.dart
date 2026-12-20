import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:shopping_app/services/api/api_service.dart';
import 'package:shopping_app/services/local_db_sf.dart';
import 'package:utility_pkg/utility_pkg.dart';

class JwtController extends GetxController {
  RxBool isLoadingAdd = false.obs;

  Future<void> loginuser() async {
    try {
      isLoadingAdd.value = true;
     
      final response = await ApiService().post(
        path: '/auth/login',
        isShowSuccess: true,
        data: {
          "username": 'emilys',
          "password": 'emilyspass',
          "expiresInMins": 30,
        },
       
      );
        await LocalDb.setValue(LocalDbStrings.JWT_TOKEN, response.data["accessToken"]);
        await LocalDb.setValue(LocalDbStrings.REFRESH_TOKEN, response.data["refreshToken"]);

      print("Response Data > ${response.data}");
    } finally {
      isLoadingAdd.value = false;
    }
  }

    Future<void> myDetails() async {
    try {
      print("Baseurl from env file >> ${dotenv.env['BASE_URL']}"); 
      isLoadingAdd.value = true;

      // final response = await ApiService().get(
      //   path: '/auth/me',
      //   isShowSuccess: true

      // );


     // Package APi 
      final response = await UtilityPkg.getApi('/auth/me', ''); 

      print("Response Data > ${response.data}");
    } on Exception catch (e) {
      print("Error >> ${e.toString()}");
    } finally {
      isLoadingAdd.value = false;
    }
  }
}
