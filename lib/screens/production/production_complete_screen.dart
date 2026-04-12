import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/production_provider.dart';
import '../../widgets/common/app_back_handler.dart';

/// Screen for completing a production batch by entering total oil produced.
/// Oil is distributed proportionally based on each batch's olive weight share.
class ProductionCompleteScreen extends StatefulWidget {
  final int productionId;

  const ProductionCompleteScreen({super.key, required this.productionId});

  @override
  State<ProductionCompleteScreen> createState() =>
      _ProductionCompleteScreenState();
}

class _ProductionCompleteScreenState extends State<ProductionCompleteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _totalOilController = TextEditingController();
  final _notesController = TextEditingController();

  double _previewTotalOil = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductionProvider>().loadProductionDetail(widget.productionId);
    });
    _totalOilController.addListener(() {
      final val = double.tryParse(
        _totalOilController.text.replaceAll(',', '.'),
      );
      setState(() {
        _previewTotalOil = val ?? 0;
      });
    });
  }

  @override
  void dispose() {
    _totalOilController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _complete() async {
    if (!_formKey.currentState!.validate()) return;

    final totalOil = double.parse(
      _totalOilController.text.replaceAll(',', '.'),
    );

    final provider = context.read<ProductionProvider>();
    final result = await provider.completeProduction(
      widget.productionId,
      totalOil,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    if (!mounted) return;

    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Üretim başarıyla tamamlandı'),
          backgroundColor: Colors.green,
        ),
      );
      // Go back to detail screen
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.errorMessage ?? 'Tamamlama başarısız',
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBackHandler(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Üretimi Tamamla'),
        ),
      body: Consumer<ProductionProvider>(
        builder: (context, provider, _) {
          final production = provider.selectedProduction;

          return SingleChildScrollView(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(context).padding.bottom + 16,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Info card
                  if (production != null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              production.productionNumber,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  Icons.scale,
                                  size: 16,
                                  color: theme.colorScheme.outline,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Toplam Zeytin: ${production.totalOliveKg.toStringAsFixed(1)} kg',
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Icon(
                                  Icons.inventory_2_outlined,
                                  size: 16,
                                  color: theme.colorScheme.outline,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${production.itemCount} müşteri partisi',
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 24),

                  Text(
                    'Toplam Üretilen Yağ',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _totalOilController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    autofocus: true,
                    decoration: const InputDecoration(
                      hintText: 'Örn: 185.5',
                      suffixText: 'Litre',
                      prefixIcon: Icon(Icons.water_drop_outlined),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Yağ miktarı giriniz';
                      final val = double.tryParse(v.replaceAll(',', '.'));
                      if (val == null || val <= 0) {
                        return 'Geçerli bir miktar giriniz';
                      }
                      return null;
                    },
                  ),

                  // Proportional distribution preview
                  if (_previewTotalOil > 0 &&
                      production != null &&
                      production.items.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Oransal Dağılım Önizlemesi',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Yağ, her müşterinin zeytin miktarı oranında dağıtılacak.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...production.items.map((item) {
                      final sharePercent = production.totalOliveKg > 0
                          ? (item.oliveWeightKg / production.totalOliveKg) *
                              100
                          : 0.0;
                      final oilLiters =
                          _previewTotalOil * (sharePercent / 100);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.customerName,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '${item.oliveWeightKg.toStringAsFixed(1)} kg zeytin  •  %${sharePercent.toStringAsFixed(1)} pay',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                        color: theme.colorScheme.outline,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${oilLiters.toStringAsFixed(2)} L',
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.amber[800],
                                    ),
                                  ),
                                  Text(
                                    'yağ',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.outline,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    // Verim göstergesi
                    if (production.totalOliveKg > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 8),
                        child: Text(
                          'Beklenen verim: %${(_previewTotalOil / production.totalOliveKg * 100).toStringAsFixed(1)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      labelText: 'Not (opsiyonel)',
                      hintText: 'Üretim notu ekleyin',
                      prefixIcon: Icon(Icons.notes_outlined),
                    ),
                    maxLines: 2,
                  ),

                  const SizedBox(height: 24),

                  FilledButton.icon(
                    onPressed: provider.isLoading ? null : _complete,
                    icon: provider.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: const Text('Üretimi Tamamla'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      ),
    );
  }
}
