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
  @override
  void initState() {
    final controller = Get.find<InvoiceController>();
    print("Customer Name >> ${controller.selectedInvoice?.customerName}");
    super.initState();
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
              SizedBox(height: 20),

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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Items", style: TextStyle(fontSize: 15)),

                  GestureDetector(
                    onTap: () async {
                      ItemMasterModel result = await Get.toNamed(
                        RouteNames.itemlsit,
                      );
                      controller.selectedInvoice?.items = [];
                      controller.selectedInvoice?.items?.add(
                        InvoiceItemModel(
                          id: result.id,
                          name: result.name,
                          price: result.price,
                          quantity: result.quantity,
                          imagePath: result.imagePath ?? [],
                        ),
                      );

                      controller.update();

                      print("controller.selectedInvoice? >> ${result?.name}");

                      setState(() {});

                      print(
                        "Len > ${controller.selectedInvoice?.items?.length}",
                      );
                    },

                    child: Icon(Icons.add),
                  ),
                ],
              ).paddingSymmetric(vertical: 20),
              Expanded(
                child: ListView.builder(
                  itemCount: controller.selectedInvoice?.items?.length ?? 0,
                  itemBuilder: (context, index) {
                    final item = controller.selectedInvoice?.items?[index];
                    return ListTile(
                      subtitle: Text(
                        "Quantity : ${item?.quantity?.toString() ?? ''}",
                      ),
                      title: Text(item?.name ?? ''),
                    );
                  },
                ),
              ),
            ],
          ).paddingAll(10),
        );
      },
    );
  }
}
