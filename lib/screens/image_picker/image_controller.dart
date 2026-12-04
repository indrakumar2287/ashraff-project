import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
// // import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;

class ImagesController extends GetxController {
  RxInt selectedRows = 0.obs;
  RxInt selectedColumns = 0.obs;

  RxList<String> selectedImages = <String>[].obs;

  RxBool isSaved = true.obs;

  Future<void> pickAndCropImage(int index) async {
    try {
      final imagePicker = ImagePicker();
      XFile? file = await imagePicker.pickImage(source: ImageSource.camera);

      CroppedFile? croppedFile;
      if (file != null) {
        croppedFile = await ImageCropper().cropImage(
          sourcePath: file!.path,
          aspectRatio: CropAspectRatio(ratioX: 2, ratioY: 3),
          uiSettings: [
            AndroidUiSettings(
              toolbarTitle: 'Crop Image',
              lockAspectRatio: false,
            ),
            IOSUiSettings(title: 'Crop item photo'),
          ],

          //  uiSettings:
        );
      }

      selectedImages[index] = croppedFile?.path ?? '';
    } on Exception catch (e) {
      print("Error >> ${e.toString()}");
    }
  }

  Future<void> generateImagesPdf() async {
    // final pdf = pw.Document();

    // pdf.addPage(
    //   pw.Page(
    //     // pageFormat: PdfPageFormat.a4,
    //     build: (pw.Context context) {
    //       return pw.Center(child: pw.Text("Hello World")); // Center
    //     },
    //   ),
    // ); // Page
  }
}
