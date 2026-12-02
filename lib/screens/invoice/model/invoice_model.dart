class InvoiceModel {
   InvoiceModel({
    required this.customerName,
    required this.invoiceNo,
     this.createdAt , 
    required this.salesManName,
    this.items,
     this.totalPrice = 0,
  });

   int invoiceNo;
   String customerName;
   String salesManName;
  List<InvoiceItemModel>? items = [];
   double totalPrice;
   DateTime? createdAt = DateTime.now() ; 

  // InvoiceModel copyWith({int? quantity}) {
  //   return InvoiceModel(
  //     name: name,
  //     price: price,
  //     quantity: quantity ?? this.quantity,
  //   );
  // }
}

class InvoiceItemModel {
  InvoiceItemModel({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 0,
    this.imagePath,
  });

  int id;
  String name;
  int price;
  int quantity;
  List<String>? imagePath = [];
}

// =====

class ItemMasterModel {
  ItemMasterModel({
    required this.id,
    required this.name,
    required this.price,
    this.imagePath,
    this.quantity = 1,
    this.isSelected = false,
  });

  int id;
  String name;
  int price;
  bool isSelected;
  int quantity;
  List<String>? imagePath = [];
}
