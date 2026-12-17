import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:shopping_app/services/local_db_sf.dart';

class JwtController extends GetxController {
  RxBool isLoadingAdd = false.obs;

  Future<void> loginuser() async {
    try {
      isLoadingAdd.value = true;
      final dio = Dio();
      final response = await dio.post(
        'https://dummyjson.com/auth/login',
        data: {
          "username": 'emilys',
          "password": 'emilyspass',
          "expiresInMins": 30,
        },
        options: Options(
          headers: {'Content-type': 'application/json'},
        ),
      );
        await LocalDb.setValue(LocalDbStrings.JWT_TOKEN, response.data["accessToken"]);
        await LocalDb.setValue(LocalDbStrings.REFRESH_TOKEN, response.data["refreshToken"]);

      print("Response Data > ${response.data}");
    } on Exception catch (e) {
      print("Error >> ${e.toString()}");
    } finally {
      isLoadingAdd.value = false;
    }
  }

    Future<void> myDetails() async {
    try {
      isLoadingAdd.value = true;


      final token = await LocalDb.getValue(LocalDbStrings.JWT_TOKEN)  ; 
      final dio = Dio();
      final response = await dio.get(
        'https://dummyjson.com/auth/me',
        options: Options(
          headers: {
            'Content-type': 'application/json',
            'Authorization': 'Bearer $token', 
            },
        ),
      );

      print("Response Data > ${response.data}");
    } on Exception catch (e) {
      print("Error >> ${e.toString()}");
    } finally {
      isLoadingAdd.value = false;
    }
  }
}
