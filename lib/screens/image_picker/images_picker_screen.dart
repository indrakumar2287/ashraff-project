import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shopping_app/route_names.dart';
import 'package:shopping_app/screens/image_picker/image_controller.dart';
import 'package:shopping_app/utils/custom_toast.dart';

class ImagesPickerScreen extends StatefulWidget {
  const ImagesPickerScreen({super.key});

  @override
  State<ImagesPickerScreen> createState() => _ImagesPickerScreenState();
}

class _ImagesPickerScreenState extends State<ImagesPickerScreen> {
  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        return GetBuilder<ImagesController>(
          builder: (controller) {
            return Scaffold(
              appBar: AppBar(title: Text("Pick Images")),
              body: Column(
                children: [
                  Obx(
                    () => SizedBox(
                      height: 100,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,

                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                Text("Rows"),
                                TextField(
                                  readOnly: controller.isSaved.value,
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(),
                                  ),

                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  onChanged: (val) {
                                    controller.selectedRows.value =
                                        int.tryParse(val.toString()) ?? 0;
                                  },
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 30),
                          Expanded(
                            child: Column(
                              children: [
                                Text("Columns"),
                                TextField(
                                  readOnly: controller.isSaved.value,
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(),
                                  ),

                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  onChanged: (val) {
                                    controller.selectedColumns.value =
                                        int.tryParse(val.toString()) ?? 0;
                                  },
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 10),
                          IconButton(
                            onPressed: () {
                              controller.isSaved.value =
                                  !controller.isSaved.value;

                              if (controller.isSaved.value == true) {
                                final list = List.generate(
                                  controller.selectedRows.value *
                                      controller.selectedColumns.value,
                                  (val) => '',
                                );

                                controller.selectedImages.value = List.from(
                                  list,
                                );
                              }
                            },
                            icon: controller.isSaved.value
                                ? Icon(Icons.close)
                                : Icon(Icons.arrow_forward),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Obx(() {
                    if (controller.selectedImages.isNotEmpty) {
                      return Expanded(
                        child: GridView.builder(
                          itemCount: controller.selectedImages.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount:
                                    controller.selectedColumns.value,
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 14,
                                childAspectRatio: 0.85,
                              ),
                          itemBuilder: (context, index) {
                            final image = controller.selectedImages[index];
                            return GestureDetector(
                              onTap: () {
                                controller.pickAndCropImage(index);
                              },
                              child: Container(
                                // padding: EdgeInsets.all(5),
                                height: 100,
                                width: 100,
                                decoration: BoxDecoration(
                                  color: Colors.red.withAlpha(100),
                                  // border: Border.all(color: Colors.red),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: image.isNotEmpty
                                      ? Image.file(
                                          File(image),
                                          fit: BoxFit.cover,
                                        )
                                      : Center(child: Icon(Icons.image)),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }
                    return SizedBox();
                  }),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          if (controller.selectedColumns.value == 0 ||
                              controller.selectedRows.value == 0) {
                            showSnackBar(
                              text: "Please Add Rows and columns",
                              isSuccess: false,
                            );
                          } else {
                            controller.generateImagesPdf();
                          }
                        },
                        child: Text("Generate Pdf"),
                      ),

                      ElevatedButton(
                        onPressed: () {
                          if (controller.selectedImagesPdfBytes != null &&
                              (controller.selectedImagesPdfBytes
                                      ?.toString()
                                      ?.isNotEmpty ??
                                  true)) {
                            Get.toNamed(
                              RouteNames.pdf,
                              parameters: {
                                'pdfBytes': base64Encode(
                                  controller.selectedImagesPdfBytes,
                                ),
                              },
                            );
                          } else {
                            showSnackBar(
                              text: "Pdf Not generated",
                              isSuccess: false,
                            );
                          }
                        },
                        child: Text("Show Pdf"),
                      ),
                    ],
                  ),
                ],
              ).paddingAll(10),
            );
          },
        );
      },
    );
  }
}
