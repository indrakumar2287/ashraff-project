import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:get/state_manager.dart';
import 'package:get/utils.dart';
import 'package:utility_pkg/utility_pkg.dart';


class TableWidgets extends StatefulWidget {
  const TableWidgets({super.key});

  @override
  State<TableWidgets> createState() => _TableWidgetsState();
}

class _TableWidgetsState extends State<TableWidgets> {
  List<Map<String, dynamic>> items = [
    {"id": 54356, "name": "Laptop", "price": 45},
    {"id": 3456, "name": "Keyboard", "price": 234},
    {"id": 12222, "name": "Mouse", "price": 8765},
    {"id": 345, "name": "Keyboard", "price": 345},
  ];

  ScrollController scrollController = ScrollController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Other Widgets")),
      body: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Scrollbar(
                  controller: scrollController,
                  scrollbarOrientation: ScrollbarOrientation.bottom,
                  thumbVisibility: true,
                  thickness: 4,
                  child: SingleChildScrollView(
                    controller: scrollController,
                    scrollDirection: Axis.horizontal,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Column(
                        children: [
                          Table(
                            defaultColumnWidth: FixedColumnWidth(150),
                            border: TableBorder.all(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            textDirection: TextDirection.ltr,
                            children: [
                              TableRow(
                                decoration: BoxDecoration(color: Colors.yellow),
                                children: [
                                  Text("Name"),
                                  Text("ID"),
                                  Text("Price"),
                                  SizedBox(),
                                  SizedBox(),
                                  SizedBox(),
                                  SizedBox(),
                          
                                  //  SizedBox()
                                ],
                              ),
                              ...List.generate(items.length, (index) {
                                return TableRow(
                                  children: [
                                    Text(items[index]["name"]),
                                    Text(items[index]["id"].toString()),
                                    Text(items[index]["price"].toString()),
                                    Text(items[index]["price"].toString()),
                                    Text(items[index]["price"].toString()),
                                    GestureDetector(
                                      onTap: () {
                                        showRowUpdateDialog(index);
                                      },
                                      child: Icon(Icons.edit),
                                    ),
                                    GestureDetector(
                                      onTap: () async {
                                        await showDialog(
                                          context: context,
                                          builder: (context) {
                                            return AlertDialog(
                                              title: Text("Delete Row?"),
                                              content: Text(
                                                "Row will be deleted permanently.",
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () {
                                                    Get.back();
                                                  },
                                                  child: Text("Cancel"),
                                                ),
                          
                                                TextButton(
                                                  onPressed: () {
                                                    setState(() {
                                                      items.removeAt(index);
                                                    });
                                                    Get.back();
                                                  },
                                                  child: Text("Yes"),
                                                ),
                                              ],
                                            );
                                          },
                                        );
                                      },
                                      child: Icon(Icons.delete, color: Colors.red),
                                    ),
                          
                                    // Icon(Icons.edit)
                                  ],
                                );
                              }),
                            ],
                          ),
                    
                    SizedBox(
                      height: 20,
                    )
                      
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
         

          SizedBox(height: 20),
          myWidget()
      
        ],
      ).paddingAll(10),
    );
  }

  Future<void> showRowUpdateDialog(int index) async {
    final nameController = TextEditingController(text: items[index]["name"]);

    final priceController = TextEditingController(
      text: items[index]["price"]?.toString(),
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Edit Student"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController),
              TextField(controller: priceController),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Get.back();
              },
              child: Text("Cancel"),
            ),

            TextButton(
              onPressed: () {
                if (nameController.text.isNotEmpty &&
                    priceController.text.isNotEmpty) {
                  setState(() {
                    items[index]["name"] = nameController.text;
                    items[index]["price"] = priceController.text;
                  });
                  Get.back();
                }
              },
              child: Text("Update"),
            ),
          ],
        );
      },
    ).whenComplete(() {
      // nameController.dispose() ;
    });
  }

  Widget myWidget() {
    return UtilityPkg.colorContainerPkg("My Project");
    // return Container();
    // return UtilityPkg.colorContainerPkg("My Project");
  }

}
