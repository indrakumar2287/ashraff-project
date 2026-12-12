import 'package:dio/dio.dart';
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

    RxBool isLoadingAdd = false.obs;

  Future<void> addPost({required String title, required String body}) async {
    try {
      isLoadingAdd.value = true ; 
      final dio = Dio();
      final response = await dio.post(
        'https://jsonplaceholder.typicode.com/posts',
        data: {"title": "Test Ttitle", body: 'test Body', "userId": 1,},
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
}
