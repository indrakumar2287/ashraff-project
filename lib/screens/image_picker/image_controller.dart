import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
// import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shopping_app/utils/custom_toast.dart';

class ImagesController extends GetxController {
  RxInt selectedRows = 0.obs;
  RxInt selectedColumns = 0.obs;

  RxList<String> selectedImages = <String>[].obs;

  RxBool isSaved = false.obs;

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

  var selectedImagesPdfBytes;

  Future<Uint8List> generateImagesPdf() async {
    try {
      final pdf = pw.Document();

      // pdf.addPage(
      //   pw.Page(
      //     pageFormat: PdfPageFormat.a4,
      //     build: (pw.Context context) {
      //       return pw.Center(child: pw.Text("Hello World")); // Center
      //     },
      //   ),
      // ); // Page

      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.GridView(
              crossAxisCount: selectedColumns.value,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 0.85,
              children: selectedImages.map((imagePath) {
                return pw.Container(
                  padding: pw.EdgeInsets.all(5),
                  height: 100,
                  width: 100,
                  decoration: pw.BoxDecoration(
                    color: PdfColors.orange,
                    border: pw.Border.all(color: PdfColors.red),
                    borderRadius: pw.BorderRadius.circular(20),
                  ),
                  child: pw.ClipRRect(
                    // pw.borderRadius: pw.BorderRadius.circular(20),
                    child: imagePath.isNotEmpty
                        ? pw.Image(
                            pw.MemoryImage(File(imagePath).readAsBytesSync()),

                            // fit: BoxFit.cover,
                          )
                        : pw.Icon(pw.IconData(Icons.image.codePoint)),
                  ),
                );
              }).toList(),
            ); // Center
          },
        ),
      );

      selectedImagesPdfBytes = await pdf.save();
      print("Pdf Generated");
      showSnackBar(text: "Pdf Generated", isSuccess: true);
    } on Exception catch (e) {
      print("Error PDF >> ${e.toString()}");
      showSnackBar(text: "Pdf Error", isSuccess: false);
    }
    return selectedImagesPdfBytes;
  }


}
