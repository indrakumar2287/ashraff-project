import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shopping_app/models/item_model.dart';
import 'package:shopping_app/screens/invoice/model/invoice_model.dart';
import 'package:shopping_app/services/api/api_service.dart';

class InvoiceController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    filteredInvoices.value = List.from(invoices);
  }

  bool isEditMode = false; 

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

  RxDouble totalItemprice = 0.00.obs;
  void updateTotal() {
    totalItemprice.value = 0;
    for (int i = 0; i < (selectedInvoice?.items?.length ?? 0); i++) {
      final price =
          (double.tryParse(
                ((selectedInvoice?.items[i].price ?? 0)).toString(),
              ) ??
              1) *
          (selectedInvoice?.items[i].quantity ?? 1);
      totalItemprice.value = totalItemprice.value + (price ?? 0);
    }
  }


  @override
  void onClose() {
    _debounce?.cancel() ; 
    super.onClose();
  }



  List<ItemMasterModel> items = [
    ItemMasterModel(id: 001, name: "Mouse", price: 45),
    ItemMasterModel(id: 002, name: "Keyboard", price: 34),
    ItemMasterModel(id: 003, name: "Laptop", price: 123),
    ItemMasterModel(id: 004, name: "Wire", price: 987),
    ItemMasterModel(id: 005, name: "cable", price: 56),
    ItemMasterModel(id: 006, name: "Screen", price: 345),
    ItemMasterModel(id: 007, name: "Guard", price: 100),
  ]; 

  // TODO  : To be removed

  // final ApiService apiService;

  // final ApiService apiService = ApiService();
  // void gteData() {
  //   apiService.fetchData();
  // }


}
