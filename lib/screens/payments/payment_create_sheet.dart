import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/payment_provider.dart';
import '../../providers/batch_provider.dart';

/// Bottom sheet for creating a payment for a completed olive batch.
/// Shows payment method selection, live calculation preview, and confirms.
class PaymentCreateSheet extends StatefulWidget {
  final int oliveBatchId;
  final double oliveWeightKg;
  final double? oilProducedLiters;
  final String customerName;

  const PaymentCreateSheet({
    super.key,
    required this.oliveBatchId,
    required this.oliveWeightKg,
    this.oilProducedLiters,
    required this.customerName,
  });

  @override
  State<PaymentCreateSheet> createState() => _PaymentCreateSheetState();
}

class _PaymentCreateSheetState extends State<PaymentCreateSheet> {
  int _paymentType = 0; // 0 = Nakit, 1 = Yağ Payı

  final _pricePerKgController = TextEditingController();
  final _oilShareController = TextEditingController(text: '10');
  final _notesController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  double get _pricePerKg =>
      double.tryParse(_pricePerKgController.text.replaceAll(',', '.')) ?? 0;

  double get _oilSharePct =>
      double.tryParse(_oilShareController.text.replaceAll(',', '.')) ?? 0;

  double get _cashTotal => widget.oliveWeightKg * _pricePerKg;

  double get _facilityOilLiters =>
      (widget.oilProducedLiters ?? 0) * (_oilSharePct / 100);

  double get _customerOilLiters =>
      (widget.oilProducedLiters ?? 0) - _facilityOilLiters;

  @override
  void dispose() {
    _pricePerKgController.dispose();
    _oilShareController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final paymentProvider = context.read<PaymentProvider>();
    final batchProvider = context.read<BatchProvider>();

    dynamic result;

    if (_paymentType == 0) {
      result = await paymentProvider.createCashPayment(
        oliveBatchId: widget.oliveBatchId,
        pricePerKg: _pricePerKg,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      );
    } else {
      result = await paymentProvider.createOilSharePayment(
        oliveBatchId: widget.oliveBatchId,
        oilSharePercentage: _oilSharePct,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      );
    }

    if (!mounted) return;

    // Capture messenger BEFORE pop — after pop this widget's context is
    // deactivated. Parent scaffold's messenger handle stays valid.
    final messenger = ScaffoldMessenger.of(context);
    final errorColor = Theme.of(context).colorScheme.error;

    if (result != null) {
      // Reload batch detail to show updated payment info
      await batchProvider.loadBatchDetail(widget.oliveBatchId);
      if (!mounted) return;

      Navigator.pop(context, true);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Ödeme kaydı oluşturuldu'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            paymentProvider.errorMessage ?? 'Ödeme oluşturulamadı',
          ),
          backgroundColor: errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  children: [
                    const Icon(Icons.payments_outlined),
                    const SizedBox(width: 8),
                    Text(
                      'Ödeme Oluştur',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.customerName}  •  ${widget.oliveWeightKg.toStringAsFixed(1)} kg zeytin',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),

                const SizedBox(height: 20),

                // Payment type selector
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(
                      value: 0,
                      label: Text('Nakit'),
                      icon: Icon(Icons.money),
                    ),
                    ButtonSegment(
                      value: 1,
                      label: Text('Yağ Payı'),
                      icon: Icon(Icons.water_drop),
                    ),
                  ],
                  selected: {_paymentType},
                  onSelectionChanged: (s) => setState(() {
                    _paymentType = s.first;
                  }),
                ),

                const SizedBox(height: 20),

                // Cash payment fields
                if (_paymentType == 0) ...[
                  TextFormField(
                    controller: _pricePerKgController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Kg Başına Fiyat',
                      suffixText: '₺/kg',
                      prefixIcon: Icon(Icons.price_change_outlined),
                    ),
                    onChanged: (_) => setState(() {}),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Fiyat giriniz';
                      final val = double.tryParse(v.replaceAll(',', '.'));
                      if (val == null || val <= 0) return 'Geçerli fiyat giriniz';
                      return null;
                    },
                  ),
                  if (_pricePerKg > 0) ...[
                    const SizedBox(height: 12),
                    _SummaryTile(
                      label: 'Toplam Tutar',
                      value: currencyFormat.format(_cashTotal),
                      highlight: true,
                    ),
                    _SummaryTile(
                      label: 'Müşteri Alacak (Tüm Yağ)',
                      value: widget.oilProducedLiters != null
                          ? '${widget.oilProducedLiters!.toStringAsFixed(1)} L'
                          : 'Üretim tamamlanmadı',
                    ),
                  ],
                ],

                // Oil share payment fields
                if (_paymentType == 1) ...[
                  TextFormField(
                    controller: _oilShareController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Tesis Yağ Payı',
                      suffixText: '%',
                      hintText: 'Örn: 10',
                      helperText: 'Tesisin alacağı yağ yüzdesi (maks. %10)',
                      prefixIcon: Icon(Icons.percent),
                    ),
                    onChanged: (_) => setState(() {}),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Oran giriniz';
                      final val = double.tryParse(v.replaceAll(',', '.'));
                      if (val == null || val <= 0 || val > 10) {
                        return 'Oran 0 ile 10 arasında olmalıdır';
                      }
                      return null;
                    },
                  ),
                  if (widget.oilProducedLiters != null &&
                      widget.oilProducedLiters! > 0 &&
                      _oilSharePct > 0) ...[
                    const SizedBox(height: 12),
                    _SummaryTile(
                      label: 'Tesise Kalacak',
                      value:
                          '${_facilityOilLiters.toStringAsFixed(2)} L (%${_oilSharePct.toStringAsFixed(1)})',
                    ),
                    _SummaryTile(
                      label: 'Müşteri Alacak',
                      value: '${_customerOilLiters.toStringAsFixed(2)} L',
                      highlight: true,
                    ),
                  ] else if (widget.oilProducedLiters == null ||
                      widget.oilProducedLiters == 0) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.warning_amber,
                            color: theme.colorScheme.onErrorContainer,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Üretim henüz tamamlanmamış. Yağ payı hesabı yapılamıyor.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onErrorContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],

                const SizedBox(height: 16),

                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Not (opsiyonel)',
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                  maxLines: 2,
                ),

                const SizedBox(height: 24),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('İptal'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Consumer<PaymentProvider>(
                        builder: (context, provider, _) {
                          return FilledButton.icon(
                            onPressed: provider.isLoading ? null : _submit,
                            icon: provider.isLoading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.check),
                            label: const Text('Kaydet'),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _SummaryTile({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: highlight
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodyMedium),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: highlight ? theme.colorScheme.primary : null,
            ),
          ),
        ],
      ),
    );
  }
}
