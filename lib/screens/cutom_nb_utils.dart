// import 'package:device_info_plus/device_info_plus.dart' as di;
// import 'package:device_info_plus/device_info_plus.dart' show DeviceInfoPlugin;


import 'package:device_info_plus/device_info_plus.dart';
import 'package:get/get.dart' hide GetNumUtils;

import 'package:shopping_app/utils/app_exports.dart';
import 'package:nb_utils/nb_utils.dart';


import 'package:flutter/material.dart';
import 'dart:async';

class CutomNbUtils extends StatefulWidget {
  const CutomNbUtils({super.key});

  @override
  State<CutomNbUtils> createState() => _CutomNbUtilsState();
}

class _CutomNbUtilsState extends State<CutomNbUtils> {
  FocusNode _focusNode = FocusNode();
  // Timer? _timer; 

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

    // _timer = Timer.periodic(Duration(seconds: 2), (_) {
    //   print("Timer Called");
    //   updateLoading();
    // }); 

    super.initState();
  }

  bool mIsLoading = false;

  void updateLoading() {
    setState(() {
      mIsLoading = !mIsLoading;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: Drawer(
        child: SettingSection(
          headerPadding: EdgeInsets.only(top: 50),
          title: Text('Account Management', style: boldTextStyle(size: 24)),
          subTitle: Text(
            'Control your account',
            style: primaryTextStyle(),
          ), // Optional
          items: [
            SettingItemWidget(
              title: 'Hibernate account',
              subTitle: 'Temporary deactivate your account',
              decoration: BoxDecoration(borderRadius: radius()),
              trailing: Icon(
                Icons.keyboard_arrow_right_rounded,
                color: context.dividerColor,
              ),
              onTap: () {
                //
              },
            ),
            SettingItemWidget(
              title: 'Close account',
              subTitle:
                  'Learn about your options, and close your account if you wish',
              decoration: BoxDecoration(borderRadius: radius()),
              trailing: Icon(
                Icons.keyboard_arrow_right_rounded,
                color: context.dividerColor,
              ),
              onTap: () {
                //
              },
            ),
          ],
        ),
      ),
      appBar: AppBar(
        // actions: [
        //   // if (Platform.isIOS)
        //   //   Icon(CupertinoIcons.refresh)
        //   // else
        //   //   Icon(Icons.refresh),


        //   GestureDetector(
        //     onTap: (){
        //       RestartAppWidget.init(context);
        //     },
        //     child: Icon(Icons.refresh)),
        // ],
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
            ).paddingAll(3), 
            SizedBox(height: 20),

            TextField(focusNode: _focusNode),

            // SizedBox(height: 20),
            Container(
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                borderRadius: radiusOnly(bottomLeft: 20, bottomRight: 20),
                color: Colors.red,
              ),
              child: FittedBox(
                fit: BoxFit.cover,
                child: Icon(Icons.abc_rounded, size: 10),
              ),
            ),

            /// Timer widget
            // TimerWidget(
            //   function: () {
            //     // Do something
            //     print("Timer Called");
            //     updateLoading();
            //   },
            //   child: Text('Your Widget'),
            //   duration: Duration(seconds: 2),
            // ),

            // GoogleLogoWidget(size: 50),
            // GestureDetector(
            //   onTap: () {
            //     updateLoading(!mIsLoading);
            //   },
            //   child: Text("Loading Update"),
            // ),
            Loader().visible(mIsLoading),
            // mIsLoading == true ? CircularProgressIndicator(): SizedBox(),
            Icon(Icons.abc),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FaIcon(FontAwesomeIcons.whatsapp, color: Colors.green),
                FaIcon(FontAwesomeIcons.faceAngry),
                FaIcon(FontAwesomeIcons.x),
                FaIcon(FontAwesomeIcons.youtube),
              ],
            ),

            // TextField(),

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

            // AppButton(text: "Tap Me"),
            // PlaceHolderWidget(height: 100),
            /// Use GradientBorder while your network image is loading
            GradientBorder(
              gradient: LinearGradient(
                colors: [Colors.orange, Colors.yellow, Colors.pink],
              ),
              strokeWidth: 4.0,
              child: Container(
                height: 100,
                width: 100,
                child: Checkbox(value: true, onChanged: (_) {}),
              ),
            ),

            /// Use RoundedCheckBox widget to get nicely rounded check box
            /// It has many optional parameters to get personalized check box widget
            RoundedCheckBox(
              isChecked: true,
              text: 'Remember me',
              onTap: (val) {
                //
              },
            ),
          ],
        ).paddingAll(20),
      ),
    );
  }
}
