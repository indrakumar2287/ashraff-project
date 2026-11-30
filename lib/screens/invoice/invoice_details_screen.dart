import 'package:flutter/material.dart';
import 'package:animated_custom_dropdown/custom_dropdown.dart' as dropdown;
import 'package:get/get.dart';
import 'package:shopping_app/screens/invoice/invoice_controller.dart';

class InvoiceDetailsScreen extends StatefulWidget {
  const InvoiceDetailsScreen({super.key});

  @override
  State<InvoiceDetailsScreen> createState() => _InvoiceDetailsScreenState();
}

class _InvoiceDetailsScreenState extends State<InvoiceDetailsScreen> {


  @override
  void initState() {
    final controller = Get.find<InvoiceController>() ;
    print("Customer Name >> ${controller.selectedInvoice?.customerName}") ; 
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return GetBuilder<InvoiceController>(
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(title: Text("Invoice Details")),
          body: Column(
            children: [
              dropdown.CustomDropdown<String>(
                key: const ValueKey('user-dropdown'),
                items: controller.customers,
                initialItem: controller.selectedInvoice?.customerName,

                onChanged: (p0) {
                  controller.selectedInvoice?.customerName = p0 ?? '';
                },
                hintText: 'Select one or more users',
                labelText: 'Select Customer',
                overlayHeight: 360,
                decoration: dropdown.CustomDropdownDecoration(
                  closedFillColor: colors.surface,
                  expandedFillColor: colors.surface,
                  closedBorderRadius: BorderRadius.circular(14),
                  expandedBorderRadius: BorderRadius.circular(14),
                  closedBorder: Border.all(color: colors.outlineVariant),
                  expandedBorder: Border.all(color: colors.primary),
                  searchFieldDecoration: dropdown.SearchFieldDecoration(
                    prefixIcon: Icon(
                      Icons.search,
                      color: colors.onSurfaceVariant,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: colors.outlineVariant),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: colors.primary),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20,),
         
         
               dropdown.CustomDropdown<String>(
                key: const ValueKey('user-dropdown-salesman'),
                items: controller.salesmen,
                 initialItem: controller.selectedInvoice?.salesManName,

                onChanged: (p0) {
                  controller.selectedInvoice?.salesManName = p0 ?? '';
                },
                hintText: 'Select one or more users',
                labelText: 'Select Salesman',
                overlayHeight: 360,
                decoration: dropdown.CustomDropdownDecoration(
                  closedFillColor: colors.surface,
                  expandedFillColor: colors.surface,
                  closedBorderRadius: BorderRadius.circular(14),
                  expandedBorderRadius: BorderRadius.circular(14),
                  closedBorder: Border.all(color: colors.outlineVariant),
                  expandedBorder: Border.all(color: colors.primary),
                  searchFieldDecoration: dropdown.SearchFieldDecoration(
                    prefixIcon: Icon(
                      Icons.search,
                      color: colors.onSurfaceVariant,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: colors.outlineVariant),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: colors.primary),
                    ),
                  ),
                ),
              ),


              // Items 
             
        
         
            ],
          ).paddingAll(10),
        );
      },
    );
  }
}
