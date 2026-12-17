import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get_instance/get_instance.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:get/route_manager.dart';
import 'package:get/utils.dart';
import 'package:shopping_app/route_names.dart';
import 'package:shopping_app/screens/post/post_controller.dart';

class PostScreen extends StatefulWidget {
  const PostScreen({super.key});

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  @override
  void initState() {
    final controller = Get.find<PostController>();
    controller.fetchPosts();
    super.initState();
  }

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

              Obx(
                () => controller.isLoadingAdd.value
                    ? CircularProgressIndicator()
                    : GestureDetector(
                        onTap: () {
                          Get.toNamed(RouteNames.postDetailsScreen);
                          // controller.addPost(
                          //   title: "",
                          //   body: ""
                          // );
                        },
                        child: Icon(Icons.add),
                      ).paddingSymmetric(horizontal: 10),
              ),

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

                              return Dismissible(
                                key: UniqueKey(),
                                background: Container(color: Colors.blue),

                                onDismissed: (val) {
                                  // controller.deletePost(index);
                                  if (val == DismissDirection.startToEnd) {
                                    Get.dialog(
                                      Dialog(
                                        child: Padding(
                                          padding: const EdgeInsets.all(20),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text("Do you want to delete?"),
                                              SizedBox(height: 20),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceEvenly,
                                                children: [
                                                  ElevatedButton(
                                                    onPressed: () {
                                                      Get.back();
                                                    },
                                                    child: Text("Cancel"),
                                                  ),

                                                  ElevatedButton(
                                                    onPressed: () {
                                                      controller.deletePost(
                                                        index,
                                                      );
                                                      Get.back();
                                                    },
                                                    child: Text("Delete"),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  } else {
                                    Get.toNamed(
                                      RouteNames.postDetailsScreen,
                                      parameters: {'id': post.id.toString()},
                                    );
                                  }
                                },
                                child: ListTile(
                                  onTap: () {
                                    Get.toNamed(
                                      RouteNames.postDetailsScreen,
                                      parameters: {'id': post.id.toString()},
                                    );
                                  },
                                  leading: CircleAvatar(
                                    child: Text(post.id.toString()),
                                  ),
                                  trailing: GestureDetector(
                                    onTap: () {
                                      Get.dialog(
                                        Dialog(
                                          child: Padding(
                                            padding: const EdgeInsets.all(20),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text("Do you want to delete?"),
                                                SizedBox(height: 20),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceEvenly,
                                                  children: [
                                                    ElevatedButton(
                                                      onPressed: () {
                                                        Get.back();
                                                      },
                                                      child: Text("Cancel"),
                                                    ),

                                                    ElevatedButton(
                                                      onPressed: () {
                                                        controller.deletePost(
                                                          index,
                                                        );
                                                        Get.back();
                                                      },
                                                      child: Text("Delete"),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                    child: Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                  ),

                                  title: Text(
                                    post.title ?? '',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  // subtitle: Text(post.body ?? ''),
                                ).marginSymmetric(vertical: 10),
                              );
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
