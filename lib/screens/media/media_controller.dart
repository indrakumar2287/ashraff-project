import 'dart:io';

import 'package:file_picker/file_picker.dart';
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
}
