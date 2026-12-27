import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shopping_app/services/local_db_sf.dart';
import 'package:shopping_app/utils/custom_toast.dart';

class ApiService {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: dotenv.env['BASE_URL'] ?? '',
      connectTimeout: Duration(seconds: 15),
    ),
  );

  Future<dynamic> get({
    required String path,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    bool? isShowSuccess = false,
  }) async {
    try {
      final token = await LocalDb.getValue(LocalDbStrings.JWT_TOKEN);
      final response = await dio.get(
        path,
        queryParameters: queryParameters,
        data: data,
        options: Options(
          headers: {
            'Content-type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        showSnackBar(text: "API Failed!", isSuccess: false);
      } else {
        if (isShowSuccess == true) {
          showSnackBar(text: "APi SUccess!", isSuccess: true);
        }
        return response;
      }
    } on DioException catch (e) {
      await handleError(e);
      rethrow;
    }
  }

  Future<dynamic> post({
    required String path,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    bool? isShowSuccess = false,
  }) async {
    try {
      final token = await LocalDb.getValue(LocalDbStrings.JWT_TOKEN);
      final response = await dio.post(
        path,
        queryParameters: queryParameters,
        data: data,
        options: Options(
          // headers: {
          //   'Content-type': 'application/json',
          //   'Authorization': 'Bearer $token',
          // },
          contentType: Headers.formUrlEncodedContentType
        ),
      );

      if (isShowSuccess == true) {
        showSnackBar(text: "APi SUccess!", isSuccess: true);
      }
      return response;
    } on DioException catch (e) {
      await handleError(e);
      rethrow;
    }
  }

  Future<void> handleError(DioException e) async {
    final statusCode = e.response?.statusCode;
    final message = switch (statusCode) {
      400 => 'Bad Request',
      401 => 'Unauthorized',
      403 => 'Access denied',
      500 => 'Internal Server Error',
      _ => e.message ?? 'Something Went Wrong!',
    };
    showSnackBar(text: message, isSuccess: false);
    if (statusCode == 401) {
      await refreshAccessToken();
    }
  }

  Future<void> refreshAccessToken() async {
    final refreshToken = await LocalDb.getValue(LocalDbStrings.REFRESH_TOKEN);
    final response = await dio.post(
      '/auth/refresh',
      data: {"refreshToken": refreshToken, "expiresInMins": 60},
    );

    await LocalDb.setValue(
      LocalDbStrings.JWT_TOKEN,
      response.data["accessToken"],
    );
    await LocalDb.setValue(
      LocalDbStrings.REFRESH_TOKEN,
      response.data["refreshToken"],
    );
  }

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

    return response.data["fullUrl"] as String;
  }

  Future<String> uploadFileGoogle(File file) async {
    final accessToken = dotenv.env['GOOGLE_DRIVE_ACCESS_TOKEN'];
    if (accessToken == null || accessToken.isEmpty) {
      throw StateError('Set GOOGLE_DRIVE_ACCESS_TOKEN in the local .env file.');
    }

    final extension = file.path.split('.').last.toLowerCase();
    final contentType = switch (extension) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'gif' => 'image/gif',
      'webp' => 'image/webp',
      'pdf' => 'application/pdf',
      _ => 'application/octet-stream',
    };

    try {
      final response = await dio.post(
        'https://www.googleapis.com/upload/drive/v3/files',
        queryParameters: {'uploadType': 'media', 'fields': 'id,webViewLink'},
        data: await file.readAsBytes(),
        options: Options(
          contentType: contentType,
          headers: {'Authorization': 'Bearer $accessToken'},
        ),
      );

      final fileId = response.data['id'] as String?;
      if (fileId == null || fileId.isEmpty) {
        throw StateError('Google Drive did not return a file ID.');
      }

      await dio.post(
        'https://www.googleapis.com/drive/v3/files/$fileId/permissions',
        data: {'role': 'reader', 'type': 'anyone'},
        options: Options(
          contentType: Headers.jsonContentType,
          headers: {'Authorization': 'Bearer $accessToken'},
        ),
      );

      return response.data['webViewLink'] as String? ??
          'https://drive.google.com/file/d/$fileId/view';
    } on DioException catch (e) {

      if (e.response?.statusCode == 401) {
        await refreshGoogleToken();
      }

      final statusCode = e.response?.statusCode;
      final details = e.response?.data ?? e.message ?? 'Unknown error';
      throw Exception(
        'Google Drive API failed${statusCode == null ? '' : ' ($statusCode)'}: $details',
      );
    }
  }

  Future<void> refreshGoogleToken() async {
    final response = await dio.post(
      'https://oauth2.googleapis.com/token',
      data: {
        "client_id": dotenv.env['CLIENT_ID'],
        "client_secret": dotenv.env['CLIENT_SECRET'],
        "refresh_token": dotenv.env['GOOGLE_DRIVE_REFRESH_TOKEN'],
        "grant_type": "refresh_token",
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );

    // await LocalDb.setValue(
    //   LocalDbStrings.JWT_TOKEN,
    //   response.data["accessToken"],
    // );

    print("Response > ${response.data}");
    print("Response Access token > ${response.data["access_token"]}");
  }
}
