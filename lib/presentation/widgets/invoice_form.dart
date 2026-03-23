import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../../data/models/invoice.dart';

class InvoiceForm extends StatefulWidget {
  final Invoice invoice;
  final Function(Invoice) onInvoiceChanged;

  const InvoiceForm({
    super.key,
    required this.invoice,
    required this.onInvoiceChanged,
  });

  @override
  InvoiceFormState createState() => InvoiceFormState();
}

class InvoiceFormState extends State<InvoiceForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late TextEditingController _invoiceNumberController;
  late TextEditingController _companyNameController;
  late TextEditingController _companyAddressController;
  late TextEditingController _companyPhoneController;
  late TextEditingController _companyEmailController;
  late TextEditingController _clientNameController;
  late TextEditingController _clientAddressController;
  late TextEditingController _clientPhoneController;
  late TextEditingController _clientEmailController;
  late TextEditingController _notesController;
  late TextEditingController _taxRateController;
  late TextEditingController _discountController;
  late List<InvoiceItem> _items;
  late List<List<TextEditingController>> _itemControllers;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    final invoice = widget.invoice;
    _invoiceNumberController = TextEditingController(text: invoice.invoiceNumber);
    _companyNameController = TextEditingController(text: invoice.company.name);
    _companyAddressController = TextEditingController(text: invoice.company.address);
    _companyPhoneController = TextEditingController(text: invoice.company.phone);
    _companyEmailController = TextEditingController(text: invoice.company.email);
    _clientNameController = TextEditingController(text: invoice.client.name);
    _clientAddressController = TextEditingController(text: invoice.client.address);
    _clientPhoneController = TextEditingController(text: invoice.client.phone);
    _clientEmailController = TextEditingController(text: invoice.client.email);
    _notesController = TextEditingController(text: invoice.notes);
    _taxRateController = TextEditingController(text: invoice.taxRate.toString());
    _discountController = TextEditingController(text: invoice.discount.toString());

    _items = List.from(invoice.items);
    _itemControllers = _items.map((item) => [
      TextEditingController(text: item.description),
      TextEditingController(text: item.quantity.toString()),
      TextEditingController(text: item.unitPrice.toString()),
    ]).toList();

    // Add listeners
    _invoiceNumberController.addListener(_updateInvoice);
    _companyNameController.addListener(_updateInvoice);
    _companyAddressController.addListener(_updateInvoice);
    _companyPhoneController.addListener(_updateInvoice);
    _companyEmailController.addListener(_updateInvoice);
    _clientNameController.addListener(_updateInvoice);
    _clientAddressController.addListener(_updateInvoice);
    _clientPhoneController.addListener(_updateInvoice);
    _clientEmailController.addListener(_updateInvoice);
    _notesController.addListener(_updateInvoice);
    _taxRateController.addListener(_updateInvoice);
    _discountController.addListener(_updateInvoice);
  }

  /// Expose validation to parent via this API
  bool validate() => _formKey.currentState?.validate() ?? false;

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        return Form(
          key: _formKey,
          child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('تفاصيل الفاتورة'),
              _buildInvoiceDetailsSection(),
              const SizedBox(height: 24),
              _buildSectionTitle('تفاصيل الشركة'),
              _buildCompanySection(),
              const SizedBox(height: 16),
              _buildSyncWithSettingsButton(settings),
              const SizedBox(height: 24),
              _buildSectionTitle('تفاصيل العميل'),
              _buildClientSection(),
              const SizedBox(height: 24),
              _buildSectionTitle('العناصر'),
              _buildItemsSection(),
              const SizedBox(height: 24),
              _buildSectionTitle('معلومات إضافية'),
              _buildAdditionalSection(),
            ],
          ),
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSyncWithSettingsButton(SettingsProvider settings) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        icon: const Icon(Icons.sync),
        label: const Text('مزامنة مع إعدادات الشركة'),
        onPressed: () {
          final company = settings.defaultCompany;
          if (company != null) {
            setState(() {
              _companyNameController.text = company.name;
              _companyAddressController.text = company.address;
              _companyPhoneController.text = company.phone;
              _companyEmailController.text = company.email;
            });
            _updateInvoice();

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تمت مزامنة معلومات الشركة'),
                duration: Duration(seconds: 2),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('لا توجد معلومات عن الشركة محفوظة'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildInvoiceDetailsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: _invoiceNumberController,
              decoration: const InputDecoration(
                labelText: 'رقم الفاتورة',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'رقم الفاتورة مطلوب';
                return null;
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('تاريخ الفاتورة'),
              subtitle: Text(
                '${widget.invoice.date.day}/${widget.invoice.date.month}/${widget.invoice.date.year}',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.calendar_today),
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: widget.invoice.date,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (date != null) {
                    _updateInvoiceWithDate(date);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompanySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: _companyNameController,
              decoration: const InputDecoration(
                labelText: 'اسم الشركة',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'اسم الشركة مطلوب';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _companyAddressController,
              decoration: const InputDecoration(
                labelText: 'العنوان',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _companyPhoneController,
                    decoration: const InputDecoration(
                      labelText: 'رقم الهاتف',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return null; // optional
                      final v = value.trim();
                      final good = RegExp(r'^[0-9+\-\s()]+$').hasMatch(v);
                      return good ? null : 'رقم الهاتف غير صالح';
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _companyEmailController,
                    decoration: const InputDecoration(
                      labelText: 'البريد الإلكتروني',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return null; // optional
                      final v = value.trim();
                      return v.contains('@') ? null : 'البريد الإلكتروني غير صحيح';
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClientSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: _clientNameController,
              decoration: const InputDecoration(
                labelText: 'اسم العميل',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'اسم العميل مطلوب';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _clientAddressController,
              decoration: const InputDecoration(
                labelText: 'العنوان',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _clientPhoneController,
                    decoration: const InputDecoration(
                      labelText: 'رقم الهاتف',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return null;
                      final v = value.trim();
                      final good = RegExp(r'^[0-9+\-\s()]+$').hasMatch(v);
                      return good ? null : 'رقم الهاتف غير صالح';
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _clientEmailController,
                    decoration: const InputDecoration(
                      labelText: 'البريد الإلكتروني',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return null;
                      final v = value.trim();
                      return v.contains('@') ? null : 'البريد الإلكتروني غير صحيح';
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ..._items.asMap().entries.map((entry) => _buildItemRow(entry.key)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('إضافة عنصر'),
              onPressed: _addItem,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemRow(int index) {
    if (index >= _itemControllers.length) return const SizedBox.shrink();

    final controllers = _itemControllers[index];

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: controllers[0],
                  decoration: const InputDecoration(
                    labelText: 'الوصف',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => _updateItem(index, description: value),
                  maxLines: null,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => _removeItem(index),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controllers[1],
                  decoration: const InputDecoration(
                    hintText: 'الكمية',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                  onChanged: (value) => _updateItem(index, quantity: double.tryParse(value) ?? 0),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: controllers[2],
                  decoration: const InputDecoration(
                    hintText: 'السعر',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                  onChanged: (value) => _updateItem(index, unitPrice: double.tryParse(value) ?? 0),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _taxRateController,
                    decoration: const InputDecoration(
                      labelText: 'معدل الضريبة (%)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                    validator: (value) {
                      if (value == null || value.isEmpty) return null;
                      final v = double.tryParse(value);
                      if (v == null) return 'قيمة رقمية';
                      if (v < 0 || v > 100) return 'المعدل يجب أن يكون بين 0 و100';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _discountController,
                    decoration: const InputDecoration(
                      labelText: 'الخصم (%)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                    validator: (value) {
                      if (value == null || value.isEmpty) return null;
                      final v = double.tryParse(value);
                      if (v == null) return 'قيمة رقمية';
                      if (v < 0 || v > 100) return 'الخصم يجب أن يكون بين 0 و100';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'ملاحظات',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  void _addItem() {
    setState(() {
      _items.add(InvoiceItem(
        description: '',
        quantity: 1,
        unitPrice: 0,
      ));
      _itemControllers.add([
        TextEditingController(),
        TextEditingController(text: '1'),
        TextEditingController(text: '0'),
      ]);
    });
    _updateInvoice();
  }

  void _removeItem(int index) {
    if (index < _itemControllers.length) {
      // Dispose controllers
      for (final controller in _itemControllers[index]) {
        controller.dispose();
      }

      setState(() {
        _items.removeAt(index);
        _itemControllers.removeAt(index);
      });
      _updateInvoice();
    }
  }

  void _updateItem(int index, {String? description, double? quantity, double? unitPrice}) {
    if (index < _items.length) {
      setState(() {
        final item = _items[index];
        _items[index] = InvoiceItem(
          description: description ?? item.description,
          quantity: quantity ?? item.quantity,
          unitPrice: unitPrice ?? item.unitPrice,
          unit: item.unit,
        );
      });
      _updateInvoice();
    }
  }

  void _updateInvoice() {
    final settings = context.read<SettingsProvider>();
    final currentBrandColor = settings.defaultCompany?.brandColor;

    final updatedInvoice = Invoice(
      id: widget.invoice.id,
      invoiceNumber: _invoiceNumberController.text,
      date: widget.invoice.date,
      company: Company(
        name: _companyNameController.text,
        address: _companyAddressController.text,
        phone: _companyPhoneController.text,
        email: _companyEmailController.text,
        logo: widget.invoice.company.logo,
        taxId: widget.invoice.company.taxId,
        brandColor: currentBrandColor ?? widget.invoice.company.brandColor,
      ),
      client: Client(
        id: widget.invoice.client.id,
        name: _clientNameController.text,
        address: _clientAddressController.text,
        phone: _clientPhoneController.text,
        email: _clientEmailController.text,
        taxId: widget.invoice.client.taxId,
      ),
      items: _items,
      taxRate: double.tryParse(_taxRateController.text) ?? 0,
      discount: double.tryParse(_discountController.text) ?? 0,
      paymentTerms: widget.invoice.paymentTerms,
      notes: _notesController.text,
      currency: widget.invoice.currency,
      status: widget.invoice.status,
    );
    widget.onInvoiceChanged(updatedInvoice);
  }

  void _updateInvoiceWithDate(DateTime date) {
    final settings = context.read<SettingsProvider>();
    final currentBrandColor = settings.defaultCompany?.brandColor;

    final updatedInvoice = Invoice(
      id: widget.invoice.id,
      invoiceNumber: _invoiceNumberController.text,
      date: date,
      company: Company(
        name: _companyNameController.text,
        address: _companyAddressController.text,
        phone: _companyPhoneController.text,
        email: _companyEmailController.text,
        logo: widget.invoice.company.logo,
        taxId: widget.invoice.company.taxId,
        brandColor: currentBrandColor ?? widget.invoice.company.brandColor,
      ),
      client: Client(
        id: widget.invoice.client.id,
        name: _clientNameController.text,
        address: _clientAddressController.text,
        phone: _clientPhoneController.text,
        email: _clientEmailController.text,
        taxId: widget.invoice.client.taxId,
      ),
      items: _items,
      taxRate: double.tryParse(_taxRateController.text) ?? 0,
      discount: double.tryParse(_discountController.text) ?? 0,
      paymentTerms: widget.invoice.paymentTerms,
      notes: _notesController.text,
      currency: widget.invoice.currency,
      status: widget.invoice.status,
    );
    widget.onInvoiceChanged(updatedInvoice);
  }

  @override
  void dispose() {
    _invoiceNumberController.dispose();
    _companyNameController.dispose();
    _companyAddressController.dispose();
    _companyPhoneController.dispose();
    _companyEmailController.dispose();
    _clientNameController.dispose();
    _clientAddressController.dispose();
    _clientPhoneController.dispose();
    _clientEmailController.dispose();
    _notesController.dispose();
    _taxRateController.dispose();
    _discountController.dispose();

    // Dispose item controllers
    for (final controllerList in _itemControllers) {
      for (final controller in controllerList) {
        controller.dispose();
      }
    }

    super.dispose();
  }
}
