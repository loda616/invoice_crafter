import 'package:flutter/material.dart';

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
    this.currency = 'USD',
    this.status = InvoiceStatus.draft,
  });

  double get subtotal => items.fold(0, (sum, item) => sum + item.total);
  double get taxAmount => subtotal * (taxRate / 100);
  double get discountAmount => subtotal * (discount / 100);
  double get total => subtotal + taxAmount - discountAmount;

  Map<String, dynamic> toJson() => {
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
    'status': status.toString(),
  };

  factory Invoice.fromJson(Map<String, dynamic> json) => Invoice(
    id: json['id'],
    invoiceNumber: json['invoiceNumber'],
    date: DateTime.parse(json['date']),
    company: Company.fromJson(json['company']),
    client: Client.fromJson(json['client']),
    items: (json['items'] as List).map((item) => InvoiceItem.fromJson(item)).toList(),
    taxRate: json['taxRate'],
    discount: json['discount'],
    paymentTerms: PaymentTerms.fromJson(json['paymentTerms']),
    notes: json['notes'],
    currency: json['currency'],
    status: InvoiceStatus.values.firstWhere((e) => e.toString() == json['status']),
  );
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

  Map<String, dynamic> toJson() => {
    'name': name,
    'address': address,
    'phone': phone,
    'email': email,
    'logo': logo,
    'taxId': taxId,
    'brandColor': brandColor?.value,
  };

  factory Company.fromJson(Map<String, dynamic> json) => Company(
    name: json['name'],
    address: json['address'],
    phone: json['phone'],
    email: json['email'],
    logo: json['logo'],
    taxId: json['taxId'],
    brandColor: json['brandColor'] != null ? Color(json['brandColor']) : null,
  );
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

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'address': address,
    'phone': phone,
    'email': email,
    'taxId': taxId,
  };

  factory Client.fromJson(Map<String, dynamic> json) => Client(
    id: json['id'],
    name: json['name'],
    address: json['address'],
    phone: json['phone'],
    email: json['email'],
    taxId: json['taxId'],
  );
}

class InvoiceItem {
  final String description;
  final double quantity;
  final double unitPrice;
  final String? unit;

  InvoiceItem({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    this.unit,
  });

  double get total => quantity * unitPrice;

  Map<String, dynamic> toJson() => {
    'description': description,
    'quantity': quantity,
    'unitPrice': unitPrice,
    'unit': unit,
  };

  factory InvoiceItem.fromJson(Map<String, dynamic> json) => InvoiceItem(
    description: json['description'],
    quantity: json['quantity'],
    unitPrice: json['unitPrice'],
    unit: json['unit'],
  );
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

  Map<String, dynamic> toJson() => {
    'dueDays': dueDays,
    'bankAccount': bankAccount,
    'paymentInstructions': paymentInstructions,
  };

  factory PaymentTerms.fromJson(Map<String, dynamic> json) => PaymentTerms(
    dueDays: json['dueDays'],
    bankAccount: json['bankAccount'],
    paymentInstructions: json['paymentInstructions'],
  );
}

enum InvoiceStatus {
  draft,
  sent,
  paid,
  overdue,
  cancelled
}