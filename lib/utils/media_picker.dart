

import 'package:file_picker/file_picker.dart';

class MediaPicker {

  static  Future<List<PlatformFile>?> pickFile({bool allowMultiple = false}) async {
    try {
      FilePickerResult? result = await FilePicker.pickFiles(
        type: FileType.any,
        withData: true,
        allowMultiple: allowMultiple
      );

      if (result != null && result.files.isNotEmpty) {
        List<PlatformFile> files = result.files;
        return files ;
      }


      return null ; 
    } on Exception catch (e) {
      print('Error picking file >> $e');
    }
  }

}
