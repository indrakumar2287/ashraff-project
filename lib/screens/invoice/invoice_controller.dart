import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shopping_app/screens/invoice/model/invoice_model.dart';

class InvoiceController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    filteredInvoices.value = List.from(invoices);
  }

  Timer? _debounce;

  InvoiceModel? selectedInvoice ; 

  TextEditingController searchController = TextEditingController();

  List<String> salesmen = ['Aarav Patel', 'Mia Shah', 'Noah Kumar'];
   List<String>  customers = ['Acme Stores', 'Bright Home', 'City Market'];
  static const products = {
    'Desk Lamp': 24.50,
    'Office Chair': 89.00,
    'Wooden Shelf': 54.75,
    'Table Clock': 18.25,
  };

  List<InvoiceModel> invoices = [
    InvoiceModel(
      customerName: 'Acme Stores',
      salesManName: 'Aarav Patel',
      invoiceNo: 001,
    ),
    InvoiceModel(
      customerName: 'City Market',
      salesManName: 'Mia Shah',
      invoiceNo: 002,
    ),
  ];

  RxList<InvoiceModel> filteredInvoices = <InvoiceModel>[].obs;

  void onSearch() {
    _debounce?.cancel();

    _debounce = Timer(Duration(seconds: 1), () {
      print("Searching....... (${searchController.text})") ;
      final text = searchController.text.toLowerCase();
      if (searchController.text.isNotEmpty) {
        filteredInvoices.value = invoices.where((item) {
          return item.customerName.toString().toLowerCase().contains(text) ||
              item.salesManName.toString().toLowerCase().contains(text);
        }).toList();
      } else {
        filteredInvoices.value = List.from(invoices);
      }
    });
  }


  @override
  void onClose() {
    _debounce?.cancel() ; 
    super.onClose();
  }
}
