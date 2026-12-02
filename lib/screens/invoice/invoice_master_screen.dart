

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_utils/src/extensions/export.dart';
import 'package:intl/intl.dart';
import 'package:shopping_app/screens/invoice/invoice_controller.dart';
import 'package:shopping_app/screens/invoice/invoice_details_screen.dart';
import 'package:shopping_app/screens/invoice/model/invoice_model.dart';

class InvoiceMasterScreen extends StatefulWidget {
  const InvoiceMasterScreen({super.key});

  @override
  State<InvoiceMasterScreen> createState() => _InvoiceMasterScreenState();
}

class _InvoiceMasterScreenState extends State<InvoiceMasterScreen> {
  @override
  Widget build(BuildContext context) {
    Get.put(InvoiceController()) ; 
    return GetBuilder<InvoiceController>(
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(
            title: Text("Invoices List"),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () async {
              controller.selectedInvoice = null;
              controller.isEditMode = false; 
              final value = await Get.to(() => InvoiceDetailsScreen());
              print("Value > $value");
          }, child: Icon(Icons.add),),
          body: Column(
            children: [

              TextField(
                controller: controller.searchController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(), 
                  suffixIcon: GestureDetector(
                    onTap: (){
                      controller.searchController.clear() ;
                       controller.onSearch() ; 
                    },
                    child: Icon(Icons.close)),
                  prefixIcon: Icon(Icons.search),

                ),
                onChanged: (value){
                  controller.onSearch() ; 

                },
                

              ), 

              SizedBox(height: 20,) , 
              Obx(
                 () {
                  return Expanded(child: GridView.builder(
                    itemCount: controller.filteredInvoices.length,
                   gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
                              childAspectRatio: 1.4,
                            ),
                    itemBuilder: (context, index){
                      final invoice = controller.filteredInvoices[index] ;
                      return GestureDetector(
                        onTap: (){
                          controller.isEditMode = true; 

                          controller.selectedInvoice = InvoiceModel(
                            customerName: invoice.customerName, 
                          invoiceNo: invoice.invoiceNo, 
                          salesManName: invoice.salesManName, 
                            createdAt: invoice.createdAt,
                            items: invoice.items, 
                          ) ; 

                          Get.to(() => InvoiceDetailsScreen()); 
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: Colors.red.withAlpha(100),
                            border: Border.all(
                              color: Colors.red, 
                            
                            )
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(invoice.invoiceNo.toString()),
                                Text("Customer : ${invoice.customerName}"),
                                Text("Salesman : ${invoice.salesManName}"),
                                Text(DateFormat('dd/MM/yyyy').format(invoice.createdAt ?? DateTime.now())),
                                          
                              ],
                            ),
                          ),
                        ),
                      ) ; 
                    }));
                }
              )
        
            ],
          ).paddingAll(10),
          
        );
      }
    );
  }
}
