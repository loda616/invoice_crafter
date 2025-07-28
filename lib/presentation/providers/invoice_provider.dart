import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../../data/models/invoice.dart';
import '../../data/services/pdf_service.dart';
import '../../data/repositories/invoice_repository.dart';

class InvoiceProvider extends ChangeNotifier {
  final InvoiceRepository _repository = InvoiceRepository();
  List<Invoice> _invoices = [];
  bool _isLoading = false;
  bool _isInitialized = false;

  List<Invoice> get invoices => _invoices;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;

  InvoiceProvider() {
    // Don't load invoices in constructor to avoid blocking app startup
    _initialize();
  }

  Future<void> _initialize() async {
    if (!_isInitialized) {
      // Delay loading to allow app to start
      Future.delayed(const Duration(milliseconds: 100), () {
        loadInvoices();
      });
    }
  }

  Future<void> loadInvoices() async {
    if (_isLoading) return; // Prevent multiple concurrent loads

    _isLoading = true;
    notifyListeners();

    try {
      _invoices = await _repository.getAllInvoices();
      _isInitialized = true;
    } catch (e) {
      debugPrint('Error loading invoices: $e');
      _invoices = []; // Ensure we have a valid state
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveInvoice(Invoice invoice) async {
    try {
      await _repository.saveInvoice(invoice);
      await loadInvoices(); // Reload to get updated list
      return true;
    } catch (e) {
      debugPrint('Error saving invoice: $e');
      return false;
    }
  }

  Future<bool> deleteInvoice(String id) async {
    try {
      await _repository.deleteInvoice(id);
      await loadInvoices(); // Reload to get updated list
      return true;
    } catch (e) {
      debugPrint('Error deleting invoice: $e');
      return false;
    }
  }

  Future<bool> generatePDF(Invoice invoice) async {
    try {
      final pdfData = await PDFService.generateInvoicePDF(invoice);
      final output = await getTemporaryDirectory();
      final file = File('${output.path}/invoice_${invoice.invoiceNumber}.pdf');
      await file.writeAsBytes(pdfData);

      // For mobile, you can use share functionality
      await PDFService.shareInvoice(invoice);
      return true;
    } catch (e) {
      debugPrint('Error generating PDF: $e');
      return false;
    }
  }

  Future<bool> printInvoice(Invoice invoice) async {
    try {
      await PDFService.printInvoice(invoice);
      return true;
    } catch (e) {
      debugPrint('Error printing invoice: $e');
      return false;
    }
  }

  List<Invoice> searchInvoices(String query) {
    if (query.isEmpty) return _invoices;

    return _invoices.where((invoice) {
      return invoice.invoiceNumber.toLowerCase().contains(query.toLowerCase()) ||
          invoice.client.name.toLowerCase().contains(query.toLowerCase()) ||
          invoice.company.name.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  List<Invoice> filterByStatus(InvoiceStatus status) {
    return _invoices.where((invoice) => invoice.status == status).toList();
  }

  double get totalRevenue {
    return _invoices
        .where((invoice) => invoice.status == InvoiceStatus.paid)
        .fold(0, (sum, invoice) => sum + invoice.total);
  }

  double get pendingRevenue {
    return _invoices
        .where((invoice) => invoice.status == InvoiceStatus.sent)
        .fold(0, (sum, invoice) => sum + invoice.total);
  }

  // Helper method to refresh data
  Future<void> refresh() async {
    await loadInvoices();
  }
}