import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shopping_app/screens/chat/view/chat_screen.dart';
import 'package:shopping_app/screens/invoice/invoice_controller.dart';

class ItemListScreen extends StatefulWidget {
  const ItemListScreen({super.key});

  @override
  State<ItemListScreen> createState() => _ItemListScreenState();
}

class _ItemListScreenState extends State<ItemListScreen> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<InvoiceController>(
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(title: Text("Add Items")),
          body: Column(
            children: [
              Expanded(
                child: GridView.builder(
                  itemCount: controller.items?.length ?? 0,
                  padding: EdgeInsets.zero,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 0,
                    mainAxisSpacing: 0,
                    childAspectRatio: 0.6,
                  ),
                  itemBuilder: (context, index) {
                    final item = controller.items?[index];

                    // return ListTile(
                    //   title: Text(item?.name?.toString() ?? ''),
                    //   subtitle: Text("Price : ${item?.price?.toString()}"),
                    //   leading: Image.network(),

                    // ) ;

                    return Container(
                      padding: EdgeInsets.all(4),
                      margin: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.blue),
                        color: Colors.blue.withAlpha(100),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,

                        children: [
                          SizedBox(
                            height: 20,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(item?.id?.toString() ?? ""),

                                // Checkbox(
                                //   value: item?.isSelected ?? false,
                                //   onChanged: (val) {
                                //     item?.isSelected = !(item.isSelected);
                                //     if(item?.isSelected == true){
                                //       item?.quantity = 1 ;

                                //     }
                                //     setState(() {});
                                //   },
                                // ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              ClipOval(
                                child: Container(
                                  height: 60,
                                  width: 60,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                  ),
                                  child: Image.network(testImage),
                                ),
                              ),
                              Text(item?.name?.toString() ?? ""),
                              Text("₹ ${item?.price?.toString()}"),
                              if ((item?.quantity ?? 0) > 0)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        if ((item?.quantity ?? 1) > 1) {
                                          item?.quantity =
                                              (item?.quantity ?? 0) - 1;
                                        }
                                        setState(() {});
                                      },
                                      child: Icon(Icons.remove),
                                    ),

                                    Text(item?.quantity?.toString() ?? ""),

                                    GestureDetector(
                                      onTap: () {
                                        item?.quantity =
                                            (item?.quantity ?? 0) + 1;
                                        setState(() {});
                                        
                                      },
                                      child: Icon(Icons.add),
                                    ),
                                  ],
                                ),

                              TextButton(
                                onPressed: () {
                                  Get.back(result: item);
                                },
                                child: Text("Add"),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              ElevatedButton(onPressed: () {}, child: Text("Add Items")),
            ],
          ),
        );
      },
    );
  }
}
