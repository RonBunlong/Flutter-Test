import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_testing/models/product_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:open_file/open_file.dart';

class PdfExportHelper {
  static Future<void> exportToPdf(List<Product> products) async {
    try {
      final PdfDocument document = PdfDocument();
      final PdfPage page = document.pages.add();

      final PdfGrid grid = PdfGrid();
      grid.columns.add(count: 3);

      final PdfGridRow headerRow = grid.headers.add(1)[0];
      headerRow.cells[0].value = 'Product Name';
      headerRow.cells[1].value = 'Price (\$)';
      headerRow.cells[2].value = 'Stock';
      headerRow.style = PdfGridRowStyle(
        font: PdfStandardFont(PdfFontFamily.helvetica, 10, style: PdfFontStyle.bold),
      );

      for (final product in products) {
        final PdfGridRow row = grid.rows.add();
        row.cells[0].value = product.name;
        row.cells[1].value = product.price.toStringAsFixed(2);
        row.cells[2].value = product.stock.toString();
      }

      grid.style.cellPadding = PdfPaddings(left: 5, top: 5);

      grid.draw(
        page: page,
        bounds: Rect.fromLTWH(0, 0, page.getClientSize().width, page.getClientSize().height),
      );

      final List<int> bytes = await document.save();
      document.dispose();

      final Directory directory = await getApplicationDocumentsDirectory();
      final String path = directory.path;
      final File file = File('$path/products_export.pdf');
      await file.writeAsBytes(bytes);

      OpenFile.open(file.path);

    } catch (e) {
      print('Error exporting to PDF: $e');
    }
  }
}