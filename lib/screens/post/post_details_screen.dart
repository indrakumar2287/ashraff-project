import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get/get_utils/src/extensions/export.dart';
import 'package:shopping_app/screens/post/post_controller.dart';

class PostDetailsScreen extends StatefulWidget {
  const PostDetailsScreen({super.key});

  @override
  State<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends State<PostDetailsScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final postId = Get.parameters['id'];
      final controller = Get.find<PostController>();
      controller.fetchpostDetails(postId ?? '0');
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PostController>(
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(title: Text("Post Details")),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              detailsRow("Id", controller.idController),
              detailsRow("Title", controller.titleController),
              detailsRow("Body", controller.bodyController),

              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        // controller.addPost() ;

                        controller.patchPostDetails();
                      },
                      child: Text("Patch"),
                    ),

                    ElevatedButton(
                      onPressed: () {
                        // controller.addPost() ;

                        controller.updatePost();
                      },
                      child: Text("Update"),
                    ),
                  ],
                ),
              ),
            ],
          ).paddingAll(10),
        );
      },
    );
  }

  Widget detailsRow(String title, TextEditingController controller) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(title),
          TextField(
            controller: controller,
            maxLines: 4,
            decoration: InputDecoration(hintText: "Enter $title"),
          ),
        ],
      ),
    );
  }
}
