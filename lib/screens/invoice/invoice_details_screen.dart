import 'package:flutter/material.dart';
import 'package:animated_custom_dropdown/custom_dropdown.dart' as dropdown;
import 'package:get/get.dart';
import 'package:shopping_app/route_names.dart';
import 'package:shopping_app/screens/invoice/invoice_controller.dart';
import 'package:shopping_app/screens/invoice/model/invoice_model.dart';

class InvoiceDetailsScreen extends StatefulWidget {
  const InvoiceDetailsScreen({super.key});

  @override
  State<InvoiceDetailsScreen> createState() => _InvoiceDetailsScreenState();
}

class _InvoiceDetailsScreenState extends State<InvoiceDetailsScreen> {
  String _customerName = '';
  String _salesManName = '';

  @override
  void initState() {
    super.initState();
    final controller = Get.find<InvoiceController>();

    if (controller.isEditMode != true) {
      controller.selectedInvoice = InvoiceModel(
        customerName: '',
        salesManName: '',
        invoiceNo: 000,
      );
    }
    _customerName = controller.selectedInvoice?.customerName ?? '';
    _salesManName = controller.selectedInvoice?.salesManName ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return GetBuilder<InvoiceController>(
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(
            title: Text("Invoice Details"),
            actions: [
              GestureDetector(
                onTap: () {
                  // Navigator.pop(context, true);
                  Get.back(result: "My Name");
                },
                child: Icon(Icons.arrow_back),
              ),
            ],
          ),
          body: Column(
            children: [
              dropdown.CustomDropdown<String>(
                key: const ValueKey('user-dropdown'),
                items: controller.customers,
                initialItem: _customerName.isEmpty ? null : _customerName,

                onChanged: (p0) {
                  _customerName = p0 ?? '';
                  controller.selectedInvoice?.customerName = _customerName;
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
              SizedBox(height: 20),

              dropdown.CustomDropdown<String>(
                key: const ValueKey('user-dropdown-salesman'),
                items: controller.salesmen,
                initialItem: _salesManName.isEmpty ? null : _salesManName,

                onChanged: (p0) {
                  _salesManName = p0 ?? '';
                  controller.selectedInvoice?.salesManName = _salesManName;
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
              if (controller.isEditMode == true)
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Items", style: TextStyle(fontSize: 15)),

                        GestureDetector(
                          onTap: () async {
                            final result = await Get.toNamed(
                              RouteNames.itemlsit,
                            );
                            if (!mounted || result == null) return;

                            final invoice = controller.selectedInvoice ??=
                                InvoiceModel(
                                  customerName: _customerName,
                                  salesManName: _salesManName,
                                  invoiceNo: controller.invoices.length + 1,
                                );
                            invoice.items.add(
                              InvoiceItemModel(
                                id: result.id,
                                name: result.name,
                                price: result.price,
                                quantity: result.quantity,
                                imagePath: result.imagePath,
                              ),
                            );
                            controller.updateTotal();
                            controller.update();
                          },

                          child: Icon(Icons.add),
                        ),
                      ],
                    ).paddingSymmetric(vertical: 20),
                
                  
                  ],
                ),





              Expanded(
                child: ListView.builder(
                  itemCount: controller.selectedInvoice?.items.length ?? 0,
                  itemBuilder: (context, index) {
                    final item = controller.selectedInvoice?.items[index];
                    return ListTile(
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Price : ${item?.price.toString() ?? ''}"),
                          Text("Quantity : ${item?.quantity.toString() ?? ''}"),
                        ],
                      ),
                      title: Text(item?.name ?? ''),
                      trailing: SizedBox(
                        width: Get.width * 0.22,
                        child: Row(
                          children: [
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    if ((item?.quantity ?? 1) > 1) {
                                      item?.quantity =
                                          (item?.quantity ?? 1) - 1;

                                      controller.updateTotal();
                                      controller.update();
                                    }
                                  },
                                  child: Icon(Icons.remove),
                                ),

                                Text(item?.quantity?.toString() ?? ''),

                                GestureDetector(
                                  onTap: () {
                                    item?.quantity = (item?.quantity ?? 1) + 1;
                                    controller.updateTotal();
                                    controller.update();
                                  },
                                  child: Icon(Icons.add),
                                ),
                              ],
                            ),
                            SizedBox(width: 10),
                            GestureDetector(
                              onTap: () {
                                controller.selectedInvoice?.items?.removeAt(
                                  index,
                                );
                                controller.updateTotal();
                                controller.update();
                              },

                              child: Icon(Icons.delete, color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),


             // Images Section 
              if (controller.isEditMode == true)
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Gallery", style: TextStyle(fontSize: 15)),

                        GestureDetector(
                          onTap: () async {
                            final result = await Get.toNamed(
                              RouteNames.imagesPicker,
                            );

                            print("REsult of images > ${result}");
                          },

                          child: Icon(Icons.add),
                        ),
                      ],
                    ).paddingSymmetric(vertical: 20),
                  ],
                ),



              Container(
                padding: EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.black12.withAlpha(50),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.black12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("TOTAL", style: TextStyle(fontSize: 15)),
                        Obx(() {
                          return Text(
                            controller.totalItemprice.toString(),
                            style: TextStyle(fontSize: 15),
                          );
                        }),
                      ],
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.all(8.0),
                width: Get.width,
                child: ElevatedButton(
                  onPressed: () async {
                    // controller.selectedInvoice = controller.selectedInvoice ?? InvoiceModel(
                    //   customerName: '',
                    //   salesManName: '',
                    //   invoiceNo: 000
                    // ) ;

                    controller.invoices.add(
                      InvoiceModel(
                        customerName:
                            controller.selectedInvoice?.customerName ?? '',
                        salesManName:
                            controller.selectedInvoice?.salesManName ?? '',
                        invoiceNo: 003,
                        createdAt: DateTime.now(),
                      ),
                    );

                    controller.filteredInvoices.value = List.from(
                      controller.invoices,
                    );

                    print(
                      "controller.selectedInvoice > ${controller.selectedInvoice}",
                    );

                    setState(() {});

                    print(
                      "controller.invoices length >> ${controller.invoices?.length}",
                    );

                    // Get.back();
                    // Navigation
                    controller.isEditMode = true;

                    controller.selectedInvoice =
                        controller.invoices?.lastOrNull;

                    final result = await Get.toNamed(RouteNames.itemlsit);
                    if (!mounted || result == null) return;

                    final invoice = controller.selectedInvoice ??= InvoiceModel(
                      customerName: _customerName,
                      salesManName: _salesManName,
                      invoiceNo: controller.invoices.length + 1,
                    );
                    invoice.items.add(
                      InvoiceItemModel(
                        id: result.id,
                        name: result.name,
                        price: result.price,
                        quantity: result.quantity,
                        imagePath: result.imagePath,
                      ),
                    );

                    controller.update();
                    controller.updateTotal();

                    print("Added");
                  },
                  child: Text(controller.isEditMode ? "Update" : "Create"),
                ),
              ),
            ],
          ).paddingAll(10),
        );
      },
    );
  }
}
