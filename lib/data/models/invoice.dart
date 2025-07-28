import 'package:flutter/material.dart';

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
    return Invoice(
      id: json['id'] ?? '',
      invoiceNumber: json['invoiceNumber'] ?? '',
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      company: Company.fromJson(json['company'] ?? {}),
      client: Client.fromJson(json['client'] ?? {}),
      items: (json['items'] as List<dynamic>? ?? [])
          .map((item) => InvoiceItem.fromJson(item))
          .toList(),
      taxRate: (json['taxRate'] ?? 0).toDouble(),
      discount: (json['discount'] ?? 0).toDouble(),
      paymentTerms: PaymentTerms.fromJson(json['paymentTerms'] ?? {}),
      notes: json['notes'] ?? '',
      currency: json['currency'] ?? 'ر.س',
      status: InvoiceStatus.values.firstWhere(
            (e) => e.name == json['status'],
        orElse: () => InvoiceStatus.draft,
      ),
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
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      logo: json['logo'],
      taxId: json['taxId'],
      brandColor: json['brandColor'] != null
          ? Color(json['brandColor'] as int)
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
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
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