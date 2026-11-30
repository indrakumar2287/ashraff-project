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
    required this.quantity,
    required this.imagePath,
  });

  final int id;
  final int name;
  final int price;
  final int quantity;
  final List<String> imagePath;
}
