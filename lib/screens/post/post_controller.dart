import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:shopping_app/screens/post/post_model.dart';

class PostController extends GetxController {
  RxBool isLoading = false.obs;

  RxList<PostModel> posts = <PostModel>[].obs;

  Future<void> fetchPosts() async {
    try {
      isLoading.value = true;
      posts.clear();
      final dio = Dio();
      final response = await dio.get(
        'https://jsonplaceholder.typicode.com/posts',
      );

      List responseList = (response.data as List);
      //  print("First Data > ${responseList.firstOrNull["title"]}") ;

      for (var itemJson in responseList) {
        print("itemJson > ${itemJson}");
        PostModel postModel = PostModel.fromJson(itemJson);
        posts.add(postModel);
      }

      print("First Data Model > ${posts.firstOrNull?.title}");
      // print("Response Data> ${response.data}");
    } on Exception catch (e) {
      print("Error >> ${e.toString()}");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchpostDetails(String id) async {
    try {
      isLoading.value = true;

      final dio = Dio();
      final response = await dio.get(
        'https://jsonplaceholder.typicode.com/posts/${id}',
      );

      print("Response Data> ${response.data}");

      PostModel postModel = PostModel.fromJson(response.data);
      updatePostDetailsModel(postModel);
    } on Exception catch (e) {
      print("Error >> ${e.toString()}");
    } finally {
      isLoading.value = false;
    }
  }

  PostModel? postDetailsModel;

  void updatePostDetailsModel(PostModel model) {
    postDetailsModel = model;

    titleController.text = postDetailsModel?.title ?? '';
    bodyController.text = postDetailsModel?.body ?? '';
    idController.text = postDetailsModel?.userId?.toString() ?? '';
    update();
  }

    RxBool isLoadingAdd = false.obs;

  Future<void> addPost() async {
    try {
      isLoadingAdd.value = true;
      final dio = Dio();
      final response = await dio.post(
        'https://jsonplaceholder.typicode.com/posts',
        data: {
          "title": titleController.text,
          "body": bodyController.text,
          "userId": idController.text,
        },
        options: Options(
          headers: {
            'Content-type': 'application/json; charset=UTF-8',
            'Authorizarion': 'Bearer token',
          },
        ),
      );

      print("Response Code > ${response.statusCode}");
      print("Response Data > ${response.data}");
    } on Exception catch (e) {
      print("Error >> ${e.toString()}");
    } finally {
      isLoadingAdd.value = false;
    }
  }

  TextEditingController titleController = TextEditingController();
  TextEditingController bodyController = TextEditingController();
  TextEditingController idController = TextEditingController();

  Future<void> updatePost() async {
    try {
      isLoadingAdd.value = true;
      final dio = Dio();
      final response = await dio.put(
        'https://jsonplaceholder.typicode.com/posts/${postDetailsModel?.id.toString()}',
        data: {
          "title": titleController.text,
          "body": bodyController.text,
          "userId": idController.text,
          "id": postDetailsModel?.id.toString(),
        },
        options: Options(
          headers: {
            'Content-type': 'application/json; charset=UTF-8',
            'Authorizarion': 'Bearer token',
          },
        ),
      );

      print("Response Code > ${response.statusCode}");
      print("Response Data > ${response.data}");
    } on Exception catch (e) {
      print("Error >> ${e.toString()}");
    } finally {
      isLoadingAdd.value = false;
    }
  }

  Future<void> patchPostDetails() async {
    try {
      isLoadingAdd.value = true;
      final dio = Dio();
      final response = await dio.patch(
        'https://jsonplaceholder.typicode.com/posts/${postDetailsModel?.id.toString()}',
        data: {
          "title": titleController.text,
          // "body": bodyController.text,
          // "userId": idController.text,
          // "id": postDetailsModel?.id.toString(),
        },
        options: Options(
          headers: {
            'Content-type': 'application/json; charset=UTF-8',
            'Authorizarion': 'Bearer token',
          },
        ),
      );


      print("Response Code > ${response.statusCode}") ;
      print("Response Data > ${response.data}") ;
    } on Exception catch (e) {
      print("Error >> ${e.toString()}") ;
    } finally {
      isLoadingAdd.value = false ; 
    }
  }




  Future<void> deletePost(int index) async {
    try {
      final dio = Dio();
      final response = await dio.delete(
        'https://jsonplaceholder.typicode.com/posts/${postDetailsModel?.id.toString()}',

        options: Options(
          headers: {
            'Content-type': 'application/json; charset=UTF-8',
            'Authorizarion': 'Bearer token',
          },
        ),
      );

      print("Response Data > ${response.data}");

      posts.removeAt(index);
    } on Exception catch (e) {
      print("Error >> ${e.toString()}");
    }
  }

}
