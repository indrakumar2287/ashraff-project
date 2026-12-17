import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_utils/src/extensions/export.dart';
import 'package:shopping_app/screens/media/media_controller.dart';
import 'package:shopping_app/utils/custom_toast.dart';
import 'package:shopping_app/utils/media_picker.dart';
import 'package:url_launcher/url_launcher.dart';

class MediaScreen extends StatefulWidget {
  const MediaScreen({super.key});

  @override
  State<MediaScreen> createState() => _MediaScreenState();
}

class _MediaScreenState extends State<MediaScreen> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<MediaController>(
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(title: Text("Media Section")),
          body: Column(
            children: [
              SizedBox(
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {},
                        child: Container(
                          padding: EdgeInsets.all(10),
                          margin: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.blueGrey),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text("Media"),
                        ),
                      ),
                    ),

                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                          controller.pickAndShowFile();
                        },
                        child: Container(
                          padding: EdgeInsets.all(10),
                          margin: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.blueGrey),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text("File"),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Obx(
                () => Expanded(
                  child: Center(
                    child: controller.isLoading.value
                        ? CircularProgressIndicator()
                        : controller.fileUrl.value.isNotEmpty
                        ? TextButton.icon(
                            onPressed: () async {
                              final launched = await launchUrl(
                                Uri.parse(controller.fileUrl.value),
                                mode: LaunchMode.externalApplication,
                              );
                              if (!launched) {
                                showSnackBar(
                                  text: 'Could not open the Google Drive link.',
                                  isSuccess: false,
                                );
                              }
                            },
                            icon: Icon(Icons.open_in_new),
                            label: Text('Open in Google Drive'),
                          )
                        : SizedBox(),
                  ),
                ),
              ),
            ],
          ).paddingAll(20),
        );
      },
    );
  }
}
