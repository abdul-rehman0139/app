import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/sale.dart';

class PrinterService {
  Future<void> printReceipt(Sale sale) async {
    final doc = pw.Document();
    final df = DateFormat('yyyy-MM-dd HH:mm');

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('POS Mart', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 4),
              pw.Text('Date: ${df.format(sale.createdAt)}'),
              pw.SizedBox(height: 8),
              pw.Divider(),
              ...sale.items.map((i) => pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Expanded(child: pw.Text(i.productName)),
                      pw.Text('${i.quantity} x ${i.unitPrice.toStringAsFixed(2)}'),
                      pw.Text(i.subtotal.toStringAsFixed(2)),
                    ],
                  )),
              pw.Divider(),
              _line('Subtotal', sale.subtotal),
              _line('Discount', -sale.discount),
              _line('Tax', sale.tax),
              pw.Divider(),
              _line('TOTAL', sale.total, bold: true),
              pw.SizedBox(height: 12),
              _line('Paid', sale.paidAmount),
              _line('Change', sale.change),
              pw.SizedBox(height: 12),
              pw.Center(child: pw.Text('Thank you!')),
            ],
          );
        },
      ),
    );

    final Uint8List bytes = await doc.save();
    await Printing.layoutPdf(onLayout: (_) async => bytes);
  }

  pw.Widget _line(String label, double value, {bool bold = false}) {
    final style = pw.TextStyle(fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal);
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [pw.Text(label, style: style), pw.Text(value.toStringAsFixed(2), style: style)],
    );
  }
}
