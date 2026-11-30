# Invoice Master: Implementation Guide

This guide explains how to build a simple invoice flow in Flutter. It is
intended as a teaching reference: the sample lists are local and easy to
replace with database data later.

## What the feature does

1. The user opens **Invoice Master** from the app's home grid.
2. The user chooses a salesman, customer, date, and one or more items.
3. The user chooses how many photos to attach. The screen creates that many
   photo slots.
4. The user picks a photo for each slot and crops it.
5. The app validates the invoice, creates a PDF with the invoice details, a
   photo collage, and a QR code, then opens the PDF preview. The preview lets
   the user save, print, or share the PDF.

The QR code stores the invoice details as JSON. It stores photo file names,
not the actual photo bytes.

## Files and responsibilities

| File | Responsibility |
| --- | --- |
| `lib/route_names.dart` | Name the invoice route. |
| `lib/main.dart` | Register the screen with GetX navigation. |
| `lib/screens/home_screen.dart` | Add the Invoice Master tile to the home grid. |
| `lib/screens/invoice_master_screen.dart` | Form state, photo selection/cropping, validation, and PDF creation. |
| `pubspec.yaml` | Declare the image, PDF, and preview packages. |
| `ios/Runner/Info.plist` | Explain why the app needs access to the photo library on iOS. |

## 1. Add the packages

From the project directory, add the packages used by the feature:

```bash
flutter pub add image_cropper pdf printing
```

`image_picker` and `intl` are already used by this project. If starting in a
new project, also add them:

```bash
flutter pub add image_picker intl
```

Then run:

```bash
flutter pub get
```

On the project's Dart 3.11 setup, `image: 4.11.0` can call an API missing from
the compatible `archive` release. If dependency resolution produces that
compile error, pin the transitive image package in `pubspec.yaml`:

```yaml
dependency_overrides:
  image: 4.10.0
```

Keep this override only while the project needs it. Recheck package
compatibility before removing or updating it.

## 2. Add the route

In `lib/route_names.dart`, add a route name following the existing pattern:

```dart
static String invoiceMaster = '/invoice-master';
```

In `lib/main.dart`, import the screen:

```dart
import 'package:shopping_app/screens/invoice_master_screen.dart';
```

Then register it in the `GetMaterialApp` `getPages` list:

```dart
GetPage(
  name: RouteNames.invoiceMaster,
  page: () => const InvoiceMasterScreen(),
),
```

`Get.toNamed(RouteNames.invoiceMaster)` can now open the screen.

## 3. Add the home-grid entry

The home screen builds its cards from `HomeScreen._modules`. Add an entry to
that list in `lib/screens/home_screen.dart`:

```dart
_HomeModule(
  title: 'Invoice Master',
  description: 'Create an invoice with item photos',
  icon: Icons.receipt_long_outlined,
  color: Colors.deepOrange,
  route: RouteNames.invoiceMaster,
),
```

The existing `_ModuleCard` handles displaying the tile and navigating to its
route, so no separate click handler is needed.

## 4. Create the screen and its state

Create `lib/screens/invoice_master_screen.dart`. Use a `StatefulWidget`
because dropdown values, item rows, photo slots, and selected images change
while the user fills out the form.

Start with these imports:

```dart
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
```

The screen class is:

```dart
class InvoiceMasterScreen extends StatefulWidget {
  const InvoiceMasterScreen({super.key});

  @override
  State<InvoiceMasterScreen> createState() => _InvoiceMasterScreenState();
}
```

The state class owns the form data. Keep the sample data small and local while
teaching:

```dart
class _InvoiceMasterScreenState extends State<InvoiceMasterScreen> {
  static const _salesmen = ['Aarav Patel', 'Mia Shah', 'Noah Kumar'];
  static const _customers = ['Acme Stores', 'Bright Home', 'City Market'];
  static const _products = {
    'Desk Lamp': 24.50,
    'Office Chair': 89.00,
    'Wooden Shelf': 54.75,
    'Table Clock': 18.25,
  };

  final _imagePicker = ImagePicker();
  String? _salesman;
  String? _customer;
  String? _productToAdd;
  DateTime _invoiceDate = DateTime.now();
  final List<_InvoiceItem> _items = [];
  int _imageCount = 1;
  List<_InvoiceImage?> _images = [null];
  int? _pickingImageIndex;

  double get _total =>
      _items.fold(0, (sum, item) => sum + item.price * item.quantity);
}
```

`_pickingImageIndex` prevents a second photo picker from opening while a photo
is being selected or cropped. The `_total` getter calculates the amount from
the current item rows rather than storing a second total that could get out
of sync.

## 5. Define the two small data classes

Keep invoice rows and selected images easy to understand:

```dart
class _InvoiceItem {
  const _InvoiceItem({
    required this.name,
    required this.price,
    this.quantity = 1,
  });

  final String name;
  final double price;
  final int quantity;

  _InvoiceItem copyWith({int? quantity}) {
    return _InvoiceItem(
      name: name,
      price: price,
      quantity: quantity ?? this.quantity,
    );
  }
}

class _InvoiceImage {
  const _InvoiceImage({required this.bytes, required this.name});

  final Uint8List bytes;
  final String name;
}
```

Store image bytes instead of `dart:io File` so the PDF and preview code can
also work on Flutter platforms that don't expose local files in the same way.

## 6. Implement the form actions

### Choose the invoice date

`_pickDate()` opens Flutter's date picker and updates the form after a date is
chosen:

```dart
Future<void> _pickDate() async {
  final date = await showDatePicker(
    context: context,
    initialDate: _invoiceDate,
    firstDate: DateTime(2020),
    lastDate: DateTime(2100),
  );
  if (date != null && mounted) {
    setState(() => _invoiceDate = date);
  }
}
```

### Add an item

`_addItem()` reads `_productToAdd`. If that product is already in the invoice,
increase its quantity; otherwise, add a new row. The UI can use plus/minus
buttons to update the same row.

```dart
void _addItem() {
  final name = _productToAdd;
  if (name == null) return;

  final index = _items.indexWhere((item) => item.name == name);
  setState(() {
    if (index >= 0) {
      final item = _items[index];
      _items[index] = item.copyWith(quantity: item.quantity + 1);
    } else {
      _items.add(_InvoiceItem(name: name, price: _products[name]!));
    }
    _productToAdd = null;
  });
}
```

### Set the number of photo slots

Keep the image list the same length as the selected count. Existing photos
remain in their slots when the count increases; extra slots start empty.

```dart
void _changeImageCount(int? count) {
  if (count == null) return;
  setState(() {
    _imageCount = count;
    _images = List.generate(
      count,
      (index) => index < _images.length ? _images[index] : null,
    );
  });
}
```

Give the dropdown a small fixed range (for example 1–8) so the collage stays
manageable.

### Pick and crop one photo

`_pickAndCropImage(index)` handles one collage slot. `ImagePicker` returns a
temporary selected image; `ImageCropper` opens the platform crop UI; the
cropped bytes are saved at the same slot index.

```dart
Future<void> _pickAndCropImage(int index) async {
  try {
    setState(() => _pickingImageIndex = index);
    final picked = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;

    final cropped = await ImageCropper().cropImage(
      sourcePath: picked.path,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop item photo',
          lockAspectRatio: false,
        ),
        IOSUiSettings(title: 'Crop item photo'),
      ],
    );

    if (cropped != null && mounted) {
      final bytes = await cropped.readAsBytes();
      if (index < _images.length && mounted) {
        setState(() {
          _images[index] = _InvoiceImage(bytes: bytes, name: picked.name);
        });
      }
    }
  } catch (error) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not select or crop the image: $error')),
      );
    }
  } finally {
    if (mounted) {
      setState(() => _pickingImageIndex = null);
    }
  }
}
```

If the user cancels either picker, leave that slot unchanged. Disable other
photo slots and the photo-count dropdown while `_pickingImageIndex` is not
`null`.

## 7. Build the screen UI

The screen's `build()` method should return a `Scaffold` with an `AppBar` and
a padded `ListView`. Put these sections in order:

1. **Invoice details**: salesman and customer
   `DropdownButtonFormField<String>` controls, plus a date button that calls
   `_pickDate()`.
2. **Items**: a product dropdown, an add button calling `_addItem()`, item
   rows with quantity controls, a remove action, and the `_total`.
3. **Item photos**: a count dropdown calling `_changeImageCount()`, followed
   by a `GridView.builder`.
4. **PDF action**: a `FilledButton` calling
   `_viewAndDownloadInvoice()`.

The photo grid uses `itemCount: _imageCount`. For a slot with an image, render
`Image.memory(image.bytes, fit: BoxFit.cover)`. For an empty slot, render an
"Add photo" placeholder. Tapping either slot calls
`_pickAndCropImage(index)`. Use `shrinkWrap: true` and
`NeverScrollableScrollPhysics()` because the grid is inside the `ListView`.

Example grid structure:

```dart
GridView.builder(
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
  itemCount: _imageCount,
  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    crossAxisSpacing: 10,
    mainAxisSpacing: 10,
  ),
  itemBuilder: (context, index) {
    final image = _images[index];
    return InkWell(
      onTap: _pickingImageIndex == null
          ? () => _pickAndCropImage(index)
          : null,
      child: image == null
          ? const Center(child: Text('Pick and crop'))
          : Image.memory(image.bytes, fit: BoxFit.cover),
    );
  },
)
```

Use `NumberFormat.currency` from `intl` for the item prices and total. Keep
the currency symbol consistent between the screen and PDF.

## 8. Prepare the invoice data once

`_invoiceData()` makes one map used by both the PDF and its QR code. This is
important: generating the QR from a different set of values can make it
disagree with the printed invoice.

```dart
Map<String, dynamic> _invoiceData() {
  final invoiceNumber =
      'INV-${DateFormat('yyyyMMdd-HHmmss').format(DateTime.now())}';
  return {
    'invoiceNumber': invoiceNumber,
    'date': DateFormat('yyyy-MM-dd').format(_invoiceDate),
    'salesman': _salesman,
    'customer': _customer,
    'items': _items
        .map((item) => {
              'name': item.name,
              'quantity': item.quantity,
              'unitPrice': item.price,
              'lineTotal': item.price * item.quantity,
            })
        .toList(),
    'total': _total,
    'imageCount': _imageCount,
    'imageFiles': _images
        .whereType<_InvoiceImage>()
        .map((image) => image.name)
        .toList(),
  };
}
```

For a real business app, create invoice numbers in the backend or database to
prevent duplicates. A timestamp is sufficient for a small demo.

## 9. Validate, generate, and preview the PDF

`_viewAndDownloadInvoice()` checks the required fields and confirms that every
photo slot is filled before generating the document. Show errors with a
`SnackBar` instead of silently returning.

```dart
Future<void> _viewAndDownloadInvoice() async {
  if (_salesman == null || _customer == null || _items.isEmpty) {
    _showMessage('Select a salesman, customer, and at least one item.');
    return;
  }
  if (_images.any((image) => image == null)) {
    _showMessage('Please choose and crop all $_imageCount item photos.');
    return;
  }

  try {
    final data = _invoiceData();
    final pdfBytes = await _createInvoicePdf(data);
    if (!mounted) return;
    await Printing.layoutPdf(
      name: '${data['invoiceNumber']}.pdf',
      onLayout: (_) async => pdfBytes,
    );
  } catch (error) {
    if (mounted) {
      _showMessage('Could not create the invoice PDF: $error');
    }
  }
}
```

`Printing.layoutPdf` opens the system PDF/print preview. On supported
platforms, use its save or share action to download the generated PDF.

### Create the PDF document

Use `pdf/widgets.dart` with the `pw` prefix. A4 is the page format. The
document contains the invoice header, customer and salesman, item table,
collage, and QR code.

```dart
Future<Uint8List> _createInvoicePdf(Map<String, dynamic> data) async {
  final photos = _images
      .whereType<_InvoiceImage>()
      .map((image) => pw.MemoryImage(image.bytes))
      .toList();
  final rows = data['items'] as List<Map<String, dynamic>>;
  final document = pw.Document();

  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      build: (context) => [
        pw.Text('INVOICE'),
        pw.Text('Invoice: ${data['invoiceNumber']}'),
        pw.Text('Date: ${data['date']}'),
        pw.Text('Salesman: ${data['salesman']}'),
        pw.Text('Customer: ${data['customer']}'),
        pw.Table(
          border: pw.TableBorder.all(),
          children: [
            _pdfTableRow(['Item', 'Qty', 'Unit price', 'Total'], isHeader: true),
            ...rows.map((item) => _pdfTableRow([
                  item['name'].toString(),
                  item['quantity'].toString(),
                  item['unitPrice'].toString(),
                  item['lineTotal'].toString(),
                ])),
          ],
        ),
        pw.Text('Total: ${data['total']}'),
        pw.Text('Item photos'),
        ..._photoRows(photos),
        pw.Text('Scan for invoice data'),
        pw.BarcodeWidget(
          barcode: pw.Barcode.qrCode(),
          data: jsonEncode(data),
          width: 110,
          height: 110,
        ),
      ],
    ),
  );

  return document.save();
}
```

The example omits some spacing and styling to keep the PDF code easy to read.
Add `pw.SizedBox`, font weights, table cell padding, and formatted prices as
needed. `pw.BarcodeWidget` encodes the exact `data` map as JSON.

### Small PDF helpers

`_pdfTableRow()` avoids repeating table cell formatting:

```dart
pw.TableRow _pdfTableRow(List<String> cells, {bool isHeader = false}) {
  return pw.TableRow(
    children: cells
        .map(
          (cell) => pw.Padding(
            padding: const pw.EdgeInsets.all(6),
            child: pw.Text(cell),
          ),
        )
        .toList(),
  );
}
```

`_photoRows()` lays the photos out two per row:

```dart
List<pw.Widget> _photoRows(List<pw.MemoryImage> photos) {
  final rows = <pw.Widget>[];
  for (var index = 0; index < photos.length; index += 2) {
    final nextIndex = index + 1;
    rows.add(
      pw.Row(
        children: [
          pw.Expanded(
            child: pw.Container(
              height: 130,
              child: pw.Image(photos[index], fit: pw.BoxFit.cover),
            ),
          ),
          pw.SizedBox(width: 8),
          if (nextIndex < photos.length)
            pw.Expanded(
              child: pw.Container(
                height: 130,
                child: pw.Image(photos[nextIndex], fit: pw.BoxFit.cover),
              ),
            )
          else
            pw.Expanded(child: pw.SizedBox()),
        ],
      ),
    );
  }
  return rows;
}
```

Use a message helper for validation and generation errors:

```dart
void _showMessage(String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}
```

For consistent section headings, a small widget helper is useful:

```dart
Widget _sectionTitle(BuildContext context, String title) {
  return Text(
    title,
    style: Theme.of(context)
        .textTheme
        .titleLarge
        ?.copyWith(fontWeight: FontWeight.bold),
  );
}
```

## 10. Add iOS photo permission text

In `ios/Runner/Info.plist`, add this inside the top-level `<dict>`:

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>Select item photos to include in invoices.</string>
```

`image_picker` and `image_cropper` handle the platform picker/crop UI.
Regenerate plugin registration as needed by running `flutter pub get`.

## 11. Test the feature

After implementation:

```bash
dart format lib/screens/invoice_master_screen.dart
flutter analyze lib/route_names.dart lib/screens/home_screen.dart \
  lib/screens/invoice_master_screen.dart
flutter build apk --debug
```

Manually verify:

- The home tile opens the Invoice Master screen.
- Missing salesman, customer, item, or photo data gives a visible message.
- Changing the photo count changes the number of grid slots.
- A selected photo can be cropped, replaced, and shown in its slot.
- The PDF has the same customer, salesman, items, date, and total as the form.
- The PDF contains every selected photo and a QR code with the invoice JSON.
- The preview can save or share the generated PDF.

The existing `test/widget_test.dart` in this project is a counter smoke test,
not an invoice test. Replace or supplement it with focused invoice tests when
you start adding automated coverage for this screen.

## Suggested class and method map

| Name | Purpose |
| --- | --- |
| `InvoiceMasterScreen` | Public screen widget registered in GetX routes. |
| `_InvoiceMasterScreenState` | Owns form state and builds the screen. |
| `_InvoiceItem` | One product row: name, unit price, and quantity. |
| `_InvoiceImage` | Cropped image bytes and original picked file name. |
| `_total` | Calculates the invoice total from item rows. |
| `_pickDate()` | Opens the date picker and stores the selected date. |
| `_addItem()` | Adds a product or increments its existing quantity. |
| `_changeImageCount()` | Keeps the selected photo count and slot list aligned. |
| `_pickAndCropImage(index)` | Picks, crops, and saves an image into one slot. |
| `_invoiceData()` | Creates the shared invoice map used by PDF and QR. |
| `_viewAndDownloadInvoice()` | Validates, creates, and opens the PDF preview. |
| `_createInvoicePdf(data)` | Builds and returns the PDF bytes. |
| `_pdfTableRow(cells)` | Formats one PDF table row. |
| `_photoRows(photos)` | Arranges PDF photos into two-column rows. |
| `_showMessage(message)` | Shows validation and operation errors. |
| `_sectionTitle(context, title)` | Builds a consistent section heading. |
| `build(context)` | Draws invoice fields, item list, photo grid, and PDF button. |
