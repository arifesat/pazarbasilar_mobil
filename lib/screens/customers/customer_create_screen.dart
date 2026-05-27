import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/validators.dart';
import '../../data/models/customer.dart';
import '../../providers/customer_provider.dart';
import '../../widgets/common/app_back_handler.dart';
import '../../widgets/common/loading_widget.dart';

/// Screen for creating a new customer (admin only in UI)
class CustomerCreateScreen extends StatefulWidget {
  const CustomerCreateScreen({super.key});

  @override
  State<CustomerCreateScreen> createState() => _CustomerCreateScreenState();
}

class _CustomerCreateScreenState extends State<CustomerCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tcController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _tcController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final provider = context.read<CustomerProvider>();
    final created = await provider.createCustomer(
      CustomerCreate(
        tcKimlik: _tcController.text.trim(),
        fullName: _fullNameController.text.trim(),
        address: _addressController.text.trim(),
        phone: _phoneController.text.trim(),
      ),
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (created != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Müşteri başarıyla oluşturuldu'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop(created);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(provider.errorMessage ?? 'Müşteri oluşturulamadı'),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBackHandler(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Yeni Müşteri'),
        ),
        body: LoadingOverlay(
          isLoading: _isSubmitting,
          message: 'Kaydediliyor...',
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _tcController,
                    decoration: const InputDecoration(
                      labelText: 'T.C. Kimlik No',
                      hintText: '11 haneli T.C. Kimlik numarası',
                    ),
                    keyboardType: TextInputType.number,
                    validator: Validators.tcKimlik,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _fullNameController,
                    decoration: const InputDecoration(
                      labelText: 'Ad Soyad',
                    ),
                    validator: (value) => Validators.required(value, 'Ad Soyad'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Telefon',
                      hintText: '05XXXXXXXXX',
                    ),
                    keyboardType: TextInputType.phone,
                    validator: Validators.phone,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(
                      labelText: 'Adres',
                    ),
                    minLines: 2,
                    maxLines: 3,
                    validator: (value) => Validators.required(value, 'Adres'),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _isSubmitting ? null : _submit,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Müşteriyi Kaydet'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
