import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:get/utils.dart';
import 'package:shopping_app/screens/post/post_controller.dart';

class PostScreen extends StatefulWidget {
  const PostScreen({super.key});

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<PostController>(
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(
            title: Text("Posts"),
            actions: [
              GestureDetector(
                onTap: () {
                  controller.fetchPosts();
                },
                child: Icon(Icons.refresh),
              ).paddingSymmetric(horizontal: 10),

               Obx(()=> controller.isLoadingAdd.value ? CircularProgressIndicator() :  GestureDetector(
                onTap: () {
                  controller.addPost(
                    title: "", 
                    body: ""
                  );
                },
                child: Icon(Icons.add),
              ).paddingSymmetric(horizontal: 10),)
            ],
          ),
          body: Column(
            children: [
              Obx(
                () => Expanded(
                  child: controller.isLoading.value
                      ? Center(child: CircularProgressIndicator())
                      : Center(
                          child: ListView.builder(
                            itemCount: controller.posts.value.length,
                            itemBuilder: (context, index) {
                              final post = controller.posts[index];

                              return ListTile(
                                leading: CircleAvatar(
                                  child: Text(post.id.toString()),
                                ),
                                title: Text(post.title ?? ''),
                                subtitle: Text(post.body ?? ''),
                              ).marginSymmetric(vertical: 10);
                            },
                          ),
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
