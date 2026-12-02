class InvoiceModel {
  InvoiceModel({
    required this.customerName,
    required this.invoiceNo,
    required this.salesManName,
    List<InvoiceItemModel>? items,
    this.createdAt,
    this.totalPrice = 0,
  }) : items = items ?? [];

  int invoiceNo;
  String customerName;
  String salesManName;
  List<InvoiceItemModel> items;
  double totalPrice;
  DateTime? createdAt = DateTime.now();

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
    List<String>? imagePath,
  }) : imagePath = imagePath ?? [];

  int id;
  String name;
  int price;
  int quantity;
  List<String> imagePath;
}

// =====

class ItemMasterModel {
  ItemMasterModel({
    required this.id,
    required this.name,
    required this.price,
    List<String>? imagePath,
    this.quantity = 1,
    this.isSelected = false,
  }) : imagePath = imagePath ?? [];

  int id;
  String name;
  int price;
  bool isSelected;
  int quantity;
  List<String> imagePath;
}
