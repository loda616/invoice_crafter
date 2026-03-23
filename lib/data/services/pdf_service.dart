// data/services/pdf_service.dart
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/invoice.dart';

class PDFService {
  static Future<Uint8List> generateInvoicePDF(Invoice invoice) async {
    final pdf = pw.Document();
    // Arabic fonts
    final fontData = await rootBundle.load('assets/fonts/Amiri-Regular.ttf');
    final boldFontData = await rootBundle.load('assets/fonts/Amiri-Bold.ttf');
    final arabicFont = pw.Font.ttf(fontData);
    final arabicBoldFont = pw.Font.ttf(boldFontData);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        theme: pw.ThemeData.withFont(
          base: arabicFont,
          bold: arabicBoldFont,
        ),
        textDirection: pw.TextDirection.rtl,
        build: (context) => [
          _buildHeader(invoice, arabicBoldFont),
          pw.SizedBox(height: 40),
          _buildInvoiceInfo(invoice, arabicFont, arabicBoldFont),
          pw.SizedBox(height: 40),
          _buildPartyInfo(invoice, arabicFont, arabicBoldFont),
          pw.SizedBox(height: 40),
          _buildItemsTable(invoice, arabicFont, arabicBoldFont),
          pw.SizedBox(height: 40),
          _buildTotals(invoice, arabicFont, arabicBoldFont),
          if (invoice.notes.isNotEmpty) ...[
            pw.SizedBox(height: 40),
            _buildNotes(invoice, arabicFont, arabicBoldFont),
          ],
          pw.SizedBox(height: 40),
          _buildFooter(invoice, arabicFont),
        ],
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildHeader(Invoice invoice, pw.Font boldFont) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'فاتورة',
              style: pw.TextStyle(
                font: boldFont,
                fontSize: 32,
                color: PdfColor.fromHex('#1976D2'),
              ),
              textDirection: pw.TextDirection.rtl,
            ),
            pw.SizedBox(height: 8),
            pw.Text(
              invoice.company.name,
              style: pw.TextStyle(font: boldFont, fontSize: 20),
              textDirection: pw.TextDirection.rtl,
            ),
          ],
        ),
        if (invoice.company.logo != null)
          pw.Container(
            width: 100,
            height: 100,
            child: pw.Image(
              pw.MemoryImage(
                File(invoice.company.logo!).readAsBytesSync(),
              ),
              fit: pw.BoxFit.contain,
            ),
          )
        else ...[
          pw.Container(
            width: 100,
            height: 100,
            decoration: pw.BoxDecoration(
              color: PdfColors.grey200,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Center(
              child: pw.Text(
                invoice.company.name.isNotEmpty ? invoice.company.name.substring(0, 1) : '?',
                style: pw.TextStyle(font: boldFont, fontSize: 40, color: PdfColors.grey600),
              ),
            ),
          ),
        ],
      ],
    );
  }

  static pw.Widget _buildInvoiceInfo(Invoice invoice, pw.Font font, pw.Font boldFont) {
    final dateFormat = DateFormat('dd/MM/yyyy');
    final dueDate = invoice.date.add(Duration(days: invoice.paymentTerms.dueDays));

    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          _buildInfoColumn('رقم الفاتورة', invoice.invoiceNumber, font, boldFont),
          _buildInfoColumn('تاريخ الفاتورة', dateFormat.format(invoice.date), font, boldFont),
          _buildInfoColumn('تاريخ الاستحقاق', dateFormat.format(dueDate), font, boldFont),
        ],
      ),
    );
  }

  static pw.Widget _buildInfoColumn(String label, String value, pw.Font font, pw.Font boldFont) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(font: font, color: PdfColors.grey600, fontSize: 10),
          textDirection: pw.TextDirection.rtl,
        ),
        pw.Text(
          value,
          style: pw.TextStyle(font: boldFont, fontSize: 12),
          textDirection: pw.TextDirection.rtl,
        ),
      ],
    );
  }

  static pw.Widget _buildPartyInfo(Invoice invoice, pw.Font font, pw.Font boldFont) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'من',
                style: pw.TextStyle(
                  font: boldFont,
                  color: PdfColors.grey600,
                  fontSize: 10,
                ),
                textDirection: pw.TextDirection.rtl,
              ),
              pw.SizedBox(height: 8),
              pw.Text(invoice.company.name, style: pw.TextStyle(font: boldFont), textDirection: pw.TextDirection.rtl),
              pw.Text(invoice.company.address, style: pw.TextStyle(font: font), textDirection: pw.TextDirection.rtl),
              pw.Text(invoice.company.phone, style: pw.TextStyle(font: font), textDirection: pw.TextDirection.rtl),
              pw.Text(invoice.company.email, style: pw.TextStyle(font: font)),
              if (invoice.company.taxId != null)
                pw.Text('الرقم الضريبي: ${invoice.company.taxId}', style: pw.TextStyle(font: font), textDirection: pw.TextDirection.rtl),
            ],
          ),
        ),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'إلى',
                style: pw.TextStyle(
                  font: boldFont,
                  color: PdfColors.grey600,
                  fontSize: 10,
                ),
                textDirection: pw.TextDirection.rtl,
              ),
              pw.SizedBox(height: 8),
              pw.Text(invoice.client.name, style: pw.TextStyle(font: boldFont), textDirection: pw.TextDirection.rtl),
              pw.Text(invoice.client.address, style: pw.TextStyle(font: font), textDirection: pw.TextDirection.rtl),
              pw.Text(invoice.client.phone, style: pw.TextStyle(font: font), textDirection: pw.TextDirection.rtl),
              pw.Text(invoice.client.email, style: pw.TextStyle(font: font)),
              if (invoice.client.taxId != null)
                pw.Text('الرقم الضريبي: ${invoice.client.taxId}', style: pw.TextStyle(font: font), textDirection: pw.TextDirection.rtl),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildItemsTable(Invoice invoice, pw.Font font, pw.Font boldFont) {
    final currencyFormat = NumberFormat.currency(symbol: 'ر.س', locale: 'ar');

    return pw.Table(
      border: pw.TableBorder(
        horizontalInside: pw.BorderSide(color: PdfColors.grey300),
        bottom: pw.BorderSide(color: PdfColors.grey300),
      ),
      columnWidths: {
        0: const pw.FlexColumnWidth(3),
        1: const pw.FlexColumnWidth(1),
        2: const pw.FlexColumnWidth(1),
        3: const pw.FlexColumnWidth(1),
      },
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColors.grey100),
          children: [
            _buildTableHeader('الوصف', boldFont),
            _buildTableHeader('الكمية', boldFont, align: pw.TextAlign.center),
            _buildTableHeader('السعر', boldFont, align: pw.TextAlign.right),
            _buildTableHeader('المجموع', boldFont, align: pw.TextAlign.right),
          ],
        ),
        ...invoice.items.map((item) => pw.TableRow(
          children: [
            _buildTableCell(item.description, font),
            _buildTableCell(item.quantity.toString(), font, align: pw.TextAlign.center),
            _buildTableCell(currencyFormat.format(item.unitPrice), font, align: pw.TextAlign.right),
            _buildTableCell(currencyFormat.format(item.total), font, align: pw.TextAlign.right),
          ],
        )),
      ],
    );
  }

  static pw.Widget _buildTableHeader(String text, pw.Font font, {pw.TextAlign align = pw.TextAlign.left}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(12),
      child: pw.Text(text, style: pw.TextStyle(font: font), textAlign: align, textDirection: pw.TextDirection.rtl),
    );
  }

  static pw.Widget _buildTableCell(String text, pw.Font font, {pw.TextAlign align = pw.TextAlign.left}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(12),
      child: pw.Text(text, style: pw.TextStyle(font: font), textAlign: align, textDirection: pw.TextDirection.rtl),
    );
  }

  static pw.Widget _buildTotals(Invoice invoice, pw.Font font, pw.Font boldFont) {
    final currencyFormat = NumberFormat.currency(symbol: 'ر.س', locale: 'ar');

    return pw.Align(
      alignment: pw.Alignment.centerLeft,
      child: pw.Container(
        width: 250,
        child: pw.Column(
          children: [
            _buildTotalRow('المجموع الفرعي', currencyFormat.format(invoice.subtotal), font),
            if (invoice.taxRate > 0)
              _buildTotalRow(
                'الضريبة (${invoice.taxRate}%)',
                currencyFormat.format(invoice.taxAmount),
                font,
              ),
            if (invoice.discount > 0)
              _buildTotalRow(
                'الخصم (${invoice.discount}%)',
                '- ${currencyFormat.format(invoice.discountAmount)}',
                font,
              ),
            pw.Divider(),
            _buildTotalRow(
              'المجموع',
              currencyFormat.format(invoice.total),
              boldFont,
              isTotal: true,
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _buildTotalRow(String label, String value, pw.Font font, {bool isTotal = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              font: font,
              fontSize: isTotal ? 16 : 12,
            ),
            textDirection: pw.TextDirection.rtl,
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              font: font,
              fontSize: isTotal ? 16 : 12,
            ),
            textDirection: pw.TextDirection.rtl,
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildNotes(Invoice invoice, pw.Font font, pw.Font boldFont) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'ملاحظات',
          style: pw.TextStyle(
            font: boldFont,
            color: PdfColors.grey600,
            fontSize: 10,
          ),
          textDirection: pw.TextDirection.rtl,
        ),
        pw.SizedBox(height: 8),
        pw.Text(invoice.notes, style: pw.TextStyle(font: font), textDirection: pw.TextDirection.rtl),
      ],
    );
  }

  static pw.Widget _buildFooter(Invoice invoice, pw.Font font) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 20),
      decoration: pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: PdfColors.grey300)),
      ),
      child: pw.Column(
        children: [
          if (invoice.paymentTerms.bankAccount != null)
            pw.Text(
              'رقم الحساب البنكي: ${invoice.paymentTerms.bankAccount}',
              style: pw.TextStyle(font: font, fontSize: 10),
              textDirection: pw.TextDirection.rtl,
            ),
          if (invoice.paymentTerms.paymentInstructions != null)
            pw.Text(
              invoice.paymentTerms.paymentInstructions!,
              style: pw.TextStyle(font: font, fontSize: 10),
              textAlign: pw.TextAlign.center,
              textDirection: pw.TextDirection.rtl,
            ),
          pw.SizedBox(height: 10),
          pw.Text(
            'شكراً لتعاملكم معنا!',
            style: pw.TextStyle(font: font, fontSize: 12, color: PdfColors.grey600),
            textDirection: pw.TextDirection.rtl,
          ),
        ],
      ),
    );
  }

  static Future<void> printInvoice(Invoice invoice) async {
    final pdfData = await generateInvoicePDF(invoice);
    await Printing.layoutPdf(
      onLayout: (format) => pdfData,
      name: 'فاتورة_${invoice.invoiceNumber}',
    );
  }

  static Future<void> shareInvoice(Invoice invoice) async {
    final pdfData = await generateInvoicePDF(invoice);
    await Printing.sharePdf(
      bytes: pdfData,
      filename: 'فاتورة_${invoice.invoiceNumber}.pdf',
    );
  }
}
