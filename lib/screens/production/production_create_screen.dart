import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/production_provider.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/app_back_handler.dart';

/// Screen for starting a new production batch
class ProductionCreateScreen extends StatefulWidget {
  const ProductionCreateScreen({super.key});

  @override
  State<ProductionCreateScreen> createState() => _ProductionCreateScreenState();
}

class _ProductionCreateScreenState extends State<ProductionCreateScreen> {
  final Set<int> _selectedBatchIds = {};
  final _notesController = TextEditingController();

  List<int> _eligibleBatchIds(ProductionProvider provider) => provider
      .waitingBatches
      .where((b) => b.status == 0)
      .map((b) => b.id)
      .toList();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductionProvider>().loadWaitingBatches();
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  double get _selectedTotalKg {
    final provider = context.read<ProductionProvider>();
    final eligibleIds = _eligibleBatchIds(provider).toSet();
    return provider.waitingBatches
        .where((b) => eligibleIds.contains(b.id) && _selectedBatchIds.contains(b.id))
        .fold(0.0, (sum, b) => sum + b.oliveWeightKg);
  }

  Future<void> _startProduction() async {
    if (_selectedBatchIds.isEmpty) return;

    final provider = context.read<ProductionProvider>();
    final eligibleIds = _eligibleBatchIds(provider).toSet();
    final selectedEligibleIds = _selectedBatchIds
        .where((id) => eligibleIds.contains(id))
        .toList();

    if (selectedEligibleIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Üretime uygun parti seçilmedi')),
      );
      return;
    }

    final production = await provider.createProduction(
      selectedEligibleIds,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    if (!mounted) return;

    if (production != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Üretim başlatıldı: ${production.productionNumber}',
          ),
          backgroundColor: Colors.green,
        ),
      );
      context.pushReplacement('/production/${production.id}');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.errorMessage ?? 'Üretim başlatılamadı',
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('dd.MM.yyyy');

    return AppBackHandler(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Üretim Başlat'),
        ),
      body: Consumer<ProductionProvider>(
        builder: (context, provider, _) {
          final eligibleBatches =
              provider.waitingBatches.where((b) => b.status == 0).toList();

          if (provider.isLoading && eligibleBatches.isEmpty) {
            return const LoadingWidget(message: 'Bekleyen partiler yükleniyor...');
          }

          if (eligibleBatches.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 64,
                    color: theme.colorScheme.outline,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Bekleyen parti yok',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Üretime alınabilecek "Bekliyor" durumunda\nzeytin partisi bulunmuyor.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                ],
              ),
            );
          }

          final totalKg = _selectedTotalKg;
          const minKg = 1000.0;
          final canStart = _selectedBatchIds.isNotEmpty && totalKg >= minKg;

          return Column(
            children: [
              // Summary bar
              Container(
                color: theme.colorScheme.surfaceContainerHighest,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_selectedBatchIds.length} parti seçildi',
                            style: theme.textTheme.titleSmall,
                          ),
                          Row(
                            children: [
                              Text(
                                'Toplam: ${totalKg.toStringAsFixed(1)} kg',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: totalKg >= minKg
                                      ? Colors.green
                                      : theme.colorScheme.error,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (totalKg < minKg) ...[
                                const SizedBox(width: 8),
                                Text(
                                  '(min. ${minKg.toStringAsFixed(0)} kg)',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (_selectedBatchIds.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          setState(() => _selectedBatchIds.clear());
                        },
                        child: const Text('Temizle'),
                      ),
                  ],
                ),
              ),

              // Batch list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: eligibleBatches.length,
                  itemBuilder: (context, index) {
                    final batch = eligibleBatches[index];
                    final isSelected = _selectedBatchIds.contains(batch.id);

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      color: isSelected
                          ? theme.colorScheme.primaryContainer
                          : null,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedBatchIds.remove(batch.id);
                            } else {
                              _selectedBatchIds.add(batch.id);
                            }
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Checkbox(
                                value: isSelected,
                                onChanged: (_) {
                                  setState(() {
                                    if (isSelected) {
                                      _selectedBatchIds.remove(batch.id);
                                    } else {
                                      _selectedBatchIds.add(batch.id);
                                    }
                                  });
                                },
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          batch.batchNumber,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          '${batch.oliveWeightKg.toStringAsFixed(1)} kg',
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            color: theme.colorScheme.primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      batch.customerName,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                    Text(
                                      dateFormat.format(batch.deliveryDate),
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                        color: theme.colorScheme.outline,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Notes + action
              Container(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: MediaQuery.of(context).padding.bottom + 16,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _notesController,
                      decoration: const InputDecoration(
                        labelText: 'Not (opsiyonel)',
                        hintText: 'Üretim hakkında not ekleyin',
                        prefixIcon: Icon(Icons.notes_outlined),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: canStart && !provider.isLoading
                          ? _startProduction
                          : null,
                      icon: provider.isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.play_arrow),
                      label: Text(
                        canStart
                            ? 'Üretimi Başlat (${totalKg.toStringAsFixed(0)} kg)'
                            : totalKg < minKg && _selectedBatchIds.isNotEmpty
                                ? 'En az ${minKg.toStringAsFixed(0)} kg gerekli'
                                : 'Parti seçin',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      ),
    );
  }
}
