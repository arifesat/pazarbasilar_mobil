import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/batch_provider.dart';
import '../../providers/customer_provider.dart';
import '../../data/models/customer.dart';
import '../../data/models/olive_batch.dart';
import '../../core/utils/validators.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/app_back_handler.dart';

/// Batch create screen
class BatchCreateScreen extends StatefulWidget {
  final int? preselectedCustomerId;

  const BatchCreateScreen({
    super.key,
    this.preselectedCustomerId,
  });

  @override
  State<BatchCreateScreen> createState() => _BatchCreateScreenState();
}

class _BatchCreateScreenState extends State<BatchCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  final _notesController = TextEditingController();
  final _searchController = TextEditingController();

  Customer? _selectedCustomer;
  List<Customer> _searchResults = [];
  bool _isSearching = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.preselectedCustomerId != null) {
      _loadPreselectedCustomer();
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _notesController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPreselectedCustomer() async {
    // Load the preselected customer's info
    await context
        .read<CustomerProvider>()
        .loadCustomerDetail(widget.preselectedCustomerId!);
    final customer = context.read<CustomerProvider>().selectedCustomer;
    if (customer != null && mounted) {
      setState(() {
        _selectedCustomer = customer;
      });
    }
  }

  Future<void> _searchCustomers(String query) async {
    if (query.length < 2) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    final results =
        await context.read<CustomerProvider>().searchCustomers(query);

    if (mounted) {
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    }
  }

  void _selectCustomer(Customer customer) {
    setState(() {
      _selectedCustomer = customer;
      _searchController.clear();
      _searchResults = [];
    });
  }

  void _clearCustomer() {
    setState(() {
      _selectedCustomer = null;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCustomer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen bir müşteri seçin')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final batch = OliveBatchCreate(
      customerId: _selectedCustomer!.id,
      oliveWeightKg: double.parse(
        _weightController.text.replaceAll(',', '.'),
      ),
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    final result = await context.read<BatchProvider>().createBatch(batch);

    if (mounted) {
      setState(() => _isSubmitting = false);

      if (result != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Parti ${result.batchNumber} oluşturuldu'),
            backgroundColor: Colors.green,
          ),
        );
        context.pushReplacement('/batches/${result.id}');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.read<BatchProvider>().errorMessage ??
                'Parti oluşturulamadı'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBackHandler(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Yeni Teslimat'),
        ),
      body: LoadingOverlay(
        isLoading: _isSubmitting,
        message: 'Kaydediliyor...',
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Customer selection
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.person_outline,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Müşteri',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(' *', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                        const SizedBox(height: 12),

                        if (_selectedCustomer != null) ...[
                          // Selected customer display
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer
                                  .withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      theme.colorScheme.primaryContainer,
                                  child: Text(
                                    _selectedCustomer!.fullName[0].toUpperCase(),
                                    style: TextStyle(
                                      color:
                                          theme.colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _selectedCustomer!.fullName,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        _selectedCustomer!.phone,
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close),
                                  onPressed: _clearCustomer,
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          // Customer search
                          TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Müşteri ara (isim veya TC)...',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: _isSearching
                                  ? const Padding(
                                      padding: EdgeInsets.all(12),
                                      child: SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                            onChanged: _searchCustomers,
                          ),

                          // Search results
                          if (_searchResults.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              constraints: const BoxConstraints(maxHeight: 200),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: theme.colorScheme.outline,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ListView.builder(
                                shrinkWrap: true,
                                itemCount: _searchResults.length,
                                itemBuilder: (context, index) {
                                  final customer = _searchResults[index];
                                  return ListTile(
                                    leading: CircleAvatar(
                                      child: Text(
                                        customer.fullName[0].toUpperCase(),
                                      ),
                                    ),
                                    title: Text(customer.fullName),
                                    subtitle: Text(customer.phone),
                                    onTap: () => _selectCustomer(customer),
                                  );
                                },
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Consumer<AuthProvider>(
                            builder: (context, authProvider, _) {
                              if (!(authProvider.user?.isAdmin ?? false)) {
                                return const SizedBox.shrink();
                              }

                              return OutlinedButton.icon(
                                onPressed: () async {
                                  final created = await context.push<Customer>(
                                    '/customers/create',
                                  );
                                  if (created != null && mounted) {
                                    _selectCustomer(created);
                                  }
                                },
                                icon: const Icon(Icons.person_add_alt_1),
                                label: const Text('Yeni Müşteri Oluştur'),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Weight input
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.scale_outlined,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Zeytin Miktarı',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _weightController,
                          decoration: const InputDecoration(
                            labelText: 'Miktar (kg)',
                            hintText: 'Örn: 500',
                            suffixText: 'kg',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (value) =>
                              Validators.positiveNumber(value, 'Miktar'),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Notes
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.notes_outlined,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Notlar',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              ' (opsiyonel)',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.outline,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _notesController,
                          decoration: const InputDecoration(
                            hintText: 'Teslimat hakkında notlar...',
                          ),
                          maxLines: 3,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Submit button
                FilledButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  icon: const Icon(Icons.save),
                  label: const Text('Teslimi Kaydet'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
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
