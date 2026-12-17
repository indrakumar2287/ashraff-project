import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:get/utils.dart';
import 'package:shopping_app/screens/auth_user/jwt_controller.dart';

class JwtScreen extends StatefulWidget {
  const JwtScreen({super.key});

  @override
  State<JwtScreen> createState() => _JwtScreenState();
}

class _JwtScreenState extends State<JwtScreen> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<JwtController>(
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(title: Text("Jwt")),
          body: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        controller.loginuser();
                      },
                      child: Text("Login user"),
                    ),
                  ),
                  SizedBox(width: 20,),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        controller.myDetails();
                      },
                      child: Text("My Details"),
                    ),
                  ),
                ],
              ),

              Obx(
                () => SizedBox(
                  child: controller.isLoadingAdd.value
                      ? CircularProgressIndicator()
                      : SizedBox(),
                ),
              ),
            ],
          ).paddingAll(20),
        );
      },
    );
  }
}
