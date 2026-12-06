import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:printing/printing.dart';

class PdfScreen extends StatefulWidget {
  const PdfScreen({super.key});

  @override
  State<PdfScreen> createState() => _PdfScreenState();
}

class _PdfScreenState extends State<PdfScreen> {

   var  pdfBytes ; 

    @override
  void initState() {
    print("Args > ${Get.parameters}");
     var pdfBytess = Get.parameters['pdfBytes'].toString(); 
     pdfBytes = base64Decode(pdfBytess) ; 
    print("Bytes >> ${pdfBytes}") ; 
    super.initState();
  }
  
  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      appBar: AppBar(
        title: Text("Pdf"),
      ),
      body: Column(
        children: [
          Expanded(
            child: PdfPreview(build: (_) async => pdfBytes, 
            canDebug: true,
            allowPrinting: true,
             allowSharing: true,
            ),
          ), 
          
        ],


      ).paddingAll(10),
    );
  }
}
