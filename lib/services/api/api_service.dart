import 'dart:io';

import 'package:dio/dio.dart';

class ApiService {
  void fetchData(){
    print("Fetching Data") ; 
  }



  final Dio dio = Dio();

  Future<String> uploadFile(File file) async {
    // Multi-part api

    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path),
      'expires': '1d',
    });

    final response = await dio.post(
      "https://tmp0.cc/api/v1/upload",
      data: formData,
    );

    print("REsponse Data > ${response.data}");

    return response.data["fullUrl"] as String;
  }
}

