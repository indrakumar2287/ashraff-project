import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';


class CutomNbUtils extends StatefulWidget {
  const CutomNbUtils({super.key});

  @override
  State<CutomNbUtils> createState() => _CutomNbUtilsState();
}

class _CutomNbUtilsState extends State<CutomNbUtils> {
  FocusNode _focusNode = FocusNode();

  bool isShowButton = false;

  @override
  void initState() {
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   setState(() {
    //     isShowButton = true;
    //   });
    // });

    // afterBuildCreated(() {
    //  // Get Callback after your build widget is rendered
    // });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          // if (Platform.isIOS)
          //   Icon(CupertinoIcons.refresh)
          // else
          //   Icon(Icons.refresh),


          GestureDetector(
            onTap: (){
              RestartAppWidget.init(context);
            },
            child: Icon(Icons.refresh)),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [

            Blur(
              blur: 3,
              elevation: 10,

              child: Text("Hello", style: primaryTextStyle().copyWith(
                color: redColor, 
                fontSize: 30
              ),),
            ), 
            SizedBox(height: 20),

            TextField(focusNode: _focusNode),

            SizedBox(height: 20),

            TextField(),

            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                /// Open a new screen
                // QrScreen().launch(context);
                // Get.to(()=>QrScreen()) ;

                // /// Animate the new page (Slide, Rotate, Scale, Fade)
                // QrScreen().launch(
                //   context,
                //   pageRouteAnimation: PageRouteAnimation.Slide,
                // );
                // Get.to(()=>QrScreen(), transition: Transition.downToUp) ;

                // /// Remove all screens from back stack and opens new screen
                // QrScreen().launch(context, isNewTask: true);
                //  Get.offAll(()=>QrScreen()) ;

                // // Returns to previous Screen
                // finish(context);
                // Get.back() ;

                // // Returns to previous Screen with a result
                // finish(context, true);
                //  Get.back(result: true) ;
              },
              child: Text("Navigate to GetxWidgets"),
            ),

            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                /// Toast a String
                // toast('This is a string');
                // print("Hello Button Pressed!");
                // debugPrint("Hello Dubug Print");

                // /// Prints only if in debug or profile mode - (parameter is Object)
                // log('Your string');
                _focusNode.requestFocus();
              },
              child: Text("Focus On TextField"),
            ),

            ElevatedButton(
              onPressed: () {
                // _focusNode.unfocus() ;
                // FocusManager.instance.primaryFocus?.unfocus() ;
                hideKeyboard(context);
              },
              child: Text('Remove Focus'),
            ),

            ElevatedButton(
              onPressed: () async {
                /// Get Package Name from Native Platform (Android, iOS)
                String pName = await getPackageName();

                print("P Name . ${pName}");

                /// Get Package Name, Version Code, Version Name (Android, iOS)
                PackageInfoData info = await getPackageInfo();
                print("info >. ${info.versionName} >> ${info.packageName}");

                print("isAndroid12Above > ${ await isAndroid12Above()}");
              },
              child: Text('Device Info'),
            ),

            ElevatedButton(
              onPressed: () async {
                DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

                if (Platform.isAndroid) {
                  AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
                  print('Running on ${androidInfo.model}'); // e.g. "Moto G (4)"
                  print('Running ID ${androidInfo.id}'); // e.g. "Moto G (4)"
                  print('Running ID ${androidInfo.version?.release}'); // e.g. "Moto G (4)"
                } else if (Platform.isIOS) {
                  IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
                  print(
                    'Running on ${iosInfo.utsname.machine}',
                  ); // e.g. "iPod7,1"
                } else {
                  WebBrowserInfo webBrowserInfo =
                      await deviceInfo.webBrowserInfo;
                  print('Running on ${webBrowserInfo.userAgent}');
                }
              },
              child: Text('Device Info Plus > Pkg'),
            ),
          ],
        ).paddingAll(20),
      ),
    );
  }
}
