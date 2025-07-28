import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/invoice.dart';

class InvoiceRepository {
  static const String _invoicesKey = 'invoices';

  Future<List<Invoice>> getAllInvoices() async {
    final prefs = await SharedPreferences.getInstance();
    final invoicesJson = prefs.getStringList(_invoicesKey) ?? [];

    return invoicesJson.map((json) {
      return Invoice.fromJson(jsonDecode(json));
    }).toList();
  }

  Future<void> saveInvoice(Invoice invoice) async {
    final invoices = await getAllInvoices();

    // Update existing or add new
    final index = invoices.indexWhere((inv) => inv.id == invoice.id);
    if (index != -1) {
      invoices[index] = invoice;
    } else {
      invoices.add(invoice);
    }

    await _saveInvoices(invoices);
  }

  Future<void> deleteInvoice(String id) async {
    final invoices = await getAllInvoices();
    invoices.removeWhere((invoice) => invoice.id == id);
    await _saveInvoices(invoices);
  }

  Future<void> _saveInvoices(List<Invoice> invoices) async {
    final prefs = await SharedPreferences.getInstance();
    final invoicesJson = invoices.map((invoice) {
      return jsonEncode(invoice.toJson());
    }).toList();

    await prefs.setStringList(_invoicesKey, invoicesJson);
  }
}