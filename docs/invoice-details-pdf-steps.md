# Invoice Details PDF: Teaching Steps and Code

This guide explains how the invoice screen receives a PDF from the image
picker, appends those image pages after the invoice details, and previews or
prints/shares the completed document.

The code shown here matches the implementation in:

- [Image picker controller](../lib/screens/image_picker/image_controller.dart)
- [Image picker screen](../lib/screens/image_picker/images_picker_screen.dart)
- [Invoice details screen](../lib/screens/invoice/invoice_details_screen.dart)

The project already has `pdf`, `printing`, `image_picker`, and `image_cropper`
in `pubspec.yaml`; no package changes are needed for this feature.

## 1. Track the picker grid and selected image paths

In `ImagesController`, keep the requested grid dimensions and one path for each
image slot. Start with the grid unlocked so the user can enter its dimensions:

```dart
RxInt selectedRows = 0.obs;
RxInt selectedColumns = 0.obs;
RxList<String> selectedImages = <String>[].obs;
RxBool isSaved = false.obs;
```

When the user saves the row and column values, validate them before creating
the image slots:

```dart
if (controller.isSaved.value) {
  controller.isSaved.value = false;
  return;
}

if (controller.selectedRows.value < 1 ||
    controller.selectedColumns.value < 1) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Enter a positive row and column count.')),
  );
  return;
}

controller.selectedImages.assignAll(
  List.filled(
    controller.selectedRows.value * controller.selectedColumns.value,
    '',
  ),
);
controller.isSaved.value = true;
```

Each slot uses `pickAndCropImage`. If the user cancels, keep the slot as it
was; if camera or cropper throws, let the screen display the error:

```dart
Future<void> pickAndCropImage(int index) async {
  final imagePicker = ImagePicker();
  final file = await imagePicker.pickImage(source: ImageSource.camera);
  if (file == null) return;

  final croppedFile = await ImageCropper().cropImage(
    sourcePath: file.path,
    aspectRatio: CropAspectRatio(ratioX: 2, ratioY: 3),
    uiSettings: [
      AndroidUiSettings(toolbarTitle: 'Crop Image', lockAspectRatio: false),
      IOSUiSettings(title: 'Crop item photo'),
    ],
  );

  if (croppedFile != null) {
    selectedImages[index] = croppedFile.path;
  }
}
```

The grid item's `onTap` awaits the function and catches errors to show a
snackbar. The complete implementation is in the image picker screen linked
above.

## 2. Generate an images-only PDF and return its bytes

Add these imports to `image_controller.dart`:

```dart
import 'dart:io';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
```

`generateImagesPdf` checks that all slots are filled, reads the image files,
and creates a PDF grid. Returning `Uint8List` keeps this route result in memory
instead of needing a temporary output path:

```dart
Future<Uint8List> generateImagesPdf() async {
  final rows = selectedRows.value;
  final columns = selectedColumns.value;
  if (rows < 1 || columns < 1) {
    throw const FormatException('Enter a positive row and column count.');
  }

  final expectedImageCount = rows * columns;
  final imagePaths = selectedImages.toList();
  if (imagePaths.length != expectedImageCount ||
      imagePaths.any((path) => path.isEmpty)) {
    throw const FormatException('Select an image for every grid slot.');
  }

  final imageBytes = await Future.wait(
    imagePaths.map((path) => File(path).readAsBytes()),
  );
  final pdf = pw.Document();
  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(24),
      build: (context) => [
        pw.Text(
          'Selected Images',
          style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 16),
        pw.GridView(
          crossAxisCount: columns,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 0.8,
          children: imageBytes
              .map(
                (bytes) => pw.Container(
                  padding: const pw.EdgeInsets.all(4),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey400),
                  ),
                  child: pw.Image(
                    pw.MemoryImage(bytes),
                    fit: pw.BoxFit.contain,
                  ),
                ),
              )
              .toList(),
        ),
      ],
    ),
  );

  return pdf.save();
}
```

In `ImagesPickerScreen`, handle progress and errors, and return the generated
bytes with `Get.back(result: pdfBytes)`:

```dart
Future<void> _generatePdf(ImagesController controller) async {
  setState(() => _isGeneratingPdf = true);
  try {
    final pdfBytes = await controller.generateImagesPdf();
    if (mounted) {
      Get.back(result: pdfBytes);
    }
  } catch (error) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not generate the images PDF: $error')),
      );
    }
  } finally {
    if (mounted) {
      setState(() => _isGeneratingPdf = false);
    }
  }
}
```

Connect it to the picker button:

```dart
ElevatedButton(
  onPressed: _isGeneratingPdf ? null : () => _generatePdf(controller),
  child: Text(_isGeneratingPdf ? 'Generating...' : 'Generate PDF'),
)
```

## 3. Receive the picker result in the invoice screen

Add PDF state to `_InvoiceDetailsScreenState`:

```dart
Uint8List? _imagePdfBytes;
Uint8List? _generatedPdfBytes;
bool _isProcessingPdf = false;
```

Await the picker route and retain its PDF bytes:

```dart
final result = await Get.toNamed(RouteNames.imagesPicker);

if (!context.mounted || result == null) return;
if (result is Uint8List) {
  setState(() {
    _imagePdfBytes = result;
    _generatedPdfBytes = null;
  });
} else {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('The image picker did not return a PDF.')),
  );
}
```

Invalidate `_generatedPdfBytes` when invoice fields or items change so that
the print action won't use an outdated version.

## 4. Build invoice details, then append image pages

Import the PDF and printing libraries in `invoice_details_screen.dart`:

```dart
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
```

Build the invoice page from `InvoiceController.selectedInvoice`, including
the item table and calculated total. Then use `Printing.raster` to convert
each page of the returned image PDF to a PNG and add it as its own page after
the invoice.

The `pdf` package used here creates PDFs but does not merge existing PDF
documents directly. Rasterizing the picker PDF is the bridge that preserves
its pages in the final document. `dpi: 144` controls the raster resolution.

```dart
Future<Uint8List> _createInvoicePdf(InvoiceController controller) async {
  final invoice = controller.selectedInvoice;
  if (invoice == null) {
    throw StateError('Invoice details are not available.');
  }

  final imagePdfBytes = _imagePdfBytes;
  if (imagePdfBytes == null) {
    throw StateError('Choose and generate the invoice images PDF first.');
  }

  final total = invoice.items.fold<double>(
    0,
    (sum, item) => sum + item.price * item.quantity,
  );
  final pdf = pw.Document();
  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      build: (context) => [
        pw.Text(
          'INVOICE',
          style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 12),
        pw.Text('Invoice number: ${invoice.invoiceNo}'),
        pw.Text(
          'Date: ${invoice.createdAt?.toLocal().toString().split(' ').first ?? ''}',
        ),
        pw.Text('Customer: ${invoice.customerName}'),
        pw.Text('Salesman: ${invoice.salesManName}'),
        pw.SizedBox(height: 20),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey600),
          children: [
            _pdfTableRow(
              ['Item', 'Quantity', 'Unit price', 'Line total'],
              isHeader: true,
            ),
            ...invoice.items.map(
              (item) => _pdfTableRow([
                item.name,
                item.quantity.toString(),
                item.price.toString(),
                (item.price * item.quantity).toString(),
              ]),
            ),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Total: ${total.toStringAsFixed(2)}',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
        ),
      ],
    ),
  );

  await for (final imagePage in Printing.raster(imagePdfBytes, dpi: 144)) {
    final pageImage = pw.MemoryImage(await imagePage.toPng());
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(12),
        build: (context) =>
            pw.Center(child: pw.Image(pageImage, fit: pw.BoxFit.contain)),
      ),
    );
  }

  return pdf.save();
}
```

Format each invoice table row with a small helper:

```dart
pw.TableRow _pdfTableRow(List<String> cells, {bool isHeader = false}) {
  return pw.TableRow(
    decoration: isHeader
        ? const pw.BoxDecoration(color: PdfColors.grey300)
        : null,
    children: cells
        .map(
          (cell) => pw.Padding(
            padding: const pw.EdgeInsets.all(6),
            child: pw.Text(
              cell,
              style: pw.TextStyle(
                fontWeight:
                    isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
              ),
            ),
          ),
        )
        .toList(),
  );
}
```

## 5. Preview, print, and save/share the completed PDF

`_generatePdf` creates the final bytes, caches them, and opens a preview route:

```dart
Future<void> _generatePdf(InvoiceController controller) async {
  if (_isProcessingPdf) return;
  setState(() => _isProcessingPdf = true);
  try {
    final invoiceNo = controller.selectedInvoice?.invoiceNo;
    if (invoiceNo == null) {
      throw StateError('Invoice details are not available.');
    }
    final pdfBytes = await _createInvoicePdf(controller);
    if (!mounted) return;
    setState(() => _generatedPdfBytes = pdfBytes);
    await Get.to(
      () => _InvoicePdfPreviewScreen(
        pdfBytes: pdfBytes,
        fileName: 'invoice_$invoiceNo.pdf',
      ),
    );
  } catch (error) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not generate the invoice PDF: $error')),
      );
    }
  } finally {
    if (mounted) {
      setState(() => _isProcessingPdf = false);
    }
  }
}
```

`PdfPreview` displays the generated document and provides platform print and
share actions:

```dart
class _InvoicePdfPreviewScreen extends StatelessWidget {
  const _InvoicePdfPreviewScreen({
    required this.pdfBytes,
    required this.fileName,
  });

  final Uint8List pdfBytes;
  final String fileName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Invoice PDF')),
      body: PdfPreview(
        build: (_) async => pdfBytes,
        initialPageFormat: PdfPageFormat.a4,
        pdfFileName: fileName,
      ),
    );
  }
}
```

The invoice screen has separate buttons that call `_generatePdf` and
`_printPdf`. The print action reuses the cached PDF bytes, or creates the PDF
first if the user hasn't generated it yet:

```dart
Future<void> _printPdf(InvoiceController controller) async {
  if (_isProcessingPdf) return;
  setState(() => _isProcessingPdf = true);
  try {
    final invoiceNo = controller.selectedInvoice?.invoiceNo;
    if (invoiceNo == null) {
      throw StateError('Invoice details are not available.');
    }
    final pdfBytes = _generatedPdfBytes ?? await _createInvoicePdf(controller);
    if (!mounted) return;
    setState(() => _generatedPdfBytes = pdfBytes);
    await Printing.layoutPdf(
      name: 'invoice_$invoiceNo.pdf',
      onLayout: (_) async => pdfBytes,
    );
  } catch (error) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not print the invoice PDF: $error')),
      );
    }
  } finally {
    if (mounted) {
      setState(() => _isProcessingPdf = false);
    }
  }
}
```

`Printing.layoutPdf` opens the platform print interface. The available save or
download destination depends on the platform; the preview's share action can
also send the PDF to a supported save/share destination.

## 6. Verify the flow

- Enter positive rows and columns; the picker creates the matching number of
  slots.
- A canceled camera/crop action leaves the existing slot unchanged.
- Generating with an empty slot shows an error and does not return a partial
  PDF.
- Generating with a complete grid returns PDF bytes to the invoice screen.
- The final PDF starts with invoice details and appends every page from the
  image PDF.
- The preview displays the final document, and print/share use those PDF
  bytes.
