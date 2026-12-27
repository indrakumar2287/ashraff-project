import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:shopping_app/services/api/api_service.dart';
import 'package:shopping_app/utils/custom_toast.dart';
import 'package:shopping_app/utils/media_picker.dart';

class MediaController extends GetxController {
  RxBool isLoading = false.obs;
  RxString fileUrl = ''.obs;
  Future<void> pickAndShowFile() async {
    try {
      isLoading.value = true;
      List<PlatformFile>? files = await MediaPicker.pickFile();

      ApiService apiService = ApiService();
      if (files != null && files.isNotEmpty) {
        File file = File(files.firstOrNull?.path ?? '');
        // fileUrl.value = await apiService.uploadFile(file);
        fileUrl.value = await apiService.uploadFileGoogle(file);

        print("File URl>> ${fileUrl.value}");
      }
    } on Exception catch (e) {
      showSnackBar(text: e.toString(), isSuccess: false);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendWhatsappMsg() async {
    try {
      final accountSid = dotenv.env['TWILIO_ACCOUNT_SID'];
      final authToken = dotenv.env['TWILIO_AUTH_TOKEN'];
      if (accountSid == null ||
          accountSid.isEmpty ||
          authToken == null ||
          authToken.isEmpty) {
        throw StateError(
          'Set TWILIO_ACCOUNT_SID and TWILIO_AUTH_TOKEN in .env.',
        );
      }

      final dio = Dio();
      await dio.post(
        'https://api.twilio.com/2010-04-01/Accounts/$accountSid/Messages.json',
        data: {
          'To': 'whatsapp:+916376871570',
          'From': 'whatsapp:+17372508034',
          'ContentSid': 'HXfe5ab5f00277942d4d4200328b4d403c',
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          headers: {
            'Authorization':
                'Basic ${base64Encode(utf8.encode('$accountSid:$authToken'))}',
          },
        ),
      );

      print("MEssage Sent SUccessfully!!");
    } catch (e) {
      print("WTSP API ERROR >> $e");
    }
  }
}
