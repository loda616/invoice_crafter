import 'package:flutter/material.dart';

// Defensive JSON parsing helpers
double _safeDouble(dynamic value, [double fallback = 0]) {
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) {
    final d = double.tryParse(value);
    return d ?? fallback;
  }
  return fallback;
}

String _safeString(dynamic value, [String fallback = '']) {
  if (value is String) return value;
  return value?.toString() ?? fallback;
}

int _safeInt(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is String) {
    final i = int.tryParse(value);
    return i ?? fallback;
  }
  return fallback;
}

enum InvoiceStatus {
  draft,
  sent,
  paid,
  overdue,
  cancelled,
}

class Invoice {
  final String id;
  final String invoiceNumber;
  final DateTime date;
  final Company company;
  final Client client;
  final List<InvoiceItem> items;
  final double taxRate;
  final double discount;
  final PaymentTerms paymentTerms;
  final String notes;
  final String currency;
  final InvoiceStatus status;

  Invoice({
    required this.id,
    required this.invoiceNumber,
    required this.date,
    required this.company,
    required this.client,
    required this.items,
    this.taxRate = 0,
    this.discount = 0,
    required this.paymentTerms,
    this.notes = '',
    this.currency = 'ر.س',
    this.status = InvoiceStatus.draft,
  });

  double get subtotal {
    return items.fold(0, (sum, item) => sum + item.total);
  }

  double get taxAmount {
    return subtotal * (taxRate / 100);
  }

  double get discountAmount {
    return subtotal * (discount / 100);
  }

  double get total {
    return subtotal + taxAmount - discountAmount;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoiceNumber': invoiceNumber,
      'date': date.toIso8601String(),
      'company': company.toJson(),
      'client': client.toJson(),
      'items': items.map((item) => item.toJson()).toList(),
      'taxRate': taxRate,
      'discount': discount,
      'paymentTerms': paymentTerms.toJson(),
      'notes': notes,
      'currency': currency,
      'status': status.name,
    };
  }

  factory Invoice.fromJson(Map<String, dynamic> json) {
    final dateValue = json['date'];
    DateTime dateParsed;
    if (dateValue == null) {
      dateParsed = DateTime.now();
    } else if (dateValue is String) {
      dateParsed = DateTime.tryParse(dateValue) ?? DateTime.now();
    } else {
      dateParsed = DateTime.now();
    }

    final statusStr = (json['status'] ?? '').toString();
    final status = InvoiceStatus.values.firstWhere(
      (e) => e.name == statusStr,
      orElse: () => InvoiceStatus.draft,
    );

    return Invoice(
      id: _safeString(json['id'], ''),
      invoiceNumber: _safeString(json['invoiceNumber'], ''),
      date: dateParsed,
      company: Company.fromJson(json['company'] ?? {}),
      client: Client.fromJson(json['client'] ?? {}),
      items: (json['items'] as List<dynamic>? ?? [])
          .map((item) => InvoiceItem.fromJson(item))
          .toList(),
      taxRate: _safeDouble(json['taxRate'], 0),
      discount: _safeDouble(json['discount'], 0),
      paymentTerms: PaymentTerms.fromJson(json['paymentTerms'] ?? {}),
      notes: _safeString(json['notes'], ''),
      currency: _safeString(json['currency'], 'ر.س'),
      status: status,
    );
  }
}

class Company {
  final String name;
  final String address;
  final String phone;
  final String email;
  final String? logo;
  final String? taxId;
  final Color? brandColor;

  Company({
    required this.name,
    required this.address,
    required this.phone,
    required this.email,
    this.logo,
    this.taxId,
    this.brandColor,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'address': address,
      'phone': phone,
      'email': email,
      'logo': logo,
      'taxId': taxId,
      'brandColor': brandColor?.value,
    };
  }

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      name: _safeString(json['name'], ''),
      address: _safeString(json['address'], ''),
      phone: _safeString(json['phone'], ''),
      email: _safeString(json['email'], ''),
      logo: json['logo'],
      taxId: json['taxId'],
      brandColor: json['brandColor'] != null
          ? Color(_safeInt(json['brandColor'], 0))
          : null,
    );
  }
}

class Client {
  final String id;
  final String name;
  final String address;
  final String phone;
  final String email;
  final String? taxId;

  Client({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.email,
    this.taxId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'email': email,
      'taxId': taxId,
    };
  }

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: _safeString(json['id'], ''),
      name: _safeString(json['name'], ''),
      address: _safeString(json['address'], ''),
      phone: _safeString(json['phone'], ''),
      email: _safeString(json['email'], ''),
      taxId: json['taxId'],
    );
  }
}

class InvoiceItem {
  final String description;
  final double quantity;
  final double unitPrice;
  final String unit;

  InvoiceItem({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    this.unit = 'قطعة',
  });

  double get total => quantity * unitPrice;

  Map<String, dynamic> toJson() {
    return {
      'description': description,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'unit': unit,
    };
  }

  factory InvoiceItem.fromJson(Map<String, dynamic> json) {
    return InvoiceItem(
      description: json['description'] ?? '',
      quantity: (json['quantity'] ?? 0).toDouble(),
      unitPrice: (json['unitPrice'] ?? 0).toDouble(),
      unit: json['unit'] ?? 'قطعة',
    );
  }
}

class PaymentTerms {
  final int dueDays;
  final String? bankAccount;
  final String? paymentInstructions;

  PaymentTerms({
    required this.dueDays,
    this.bankAccount,
    this.paymentInstructions,
  });

  Map<String, dynamic> toJson() {
    return {
      'dueDays': dueDays,
      'bankAccount': bankAccount,
      'paymentInstructions': paymentInstructions,
    };
  }

  factory PaymentTerms.fromJson(Map<String, dynamic> json) {
    return PaymentTerms(
      dueDays: json['dueDays'] ?? 30,
      bankAccount: json['bankAccount'],
      paymentInstructions: json['paymentInstructions'],
    );
  }
}
