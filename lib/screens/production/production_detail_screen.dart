import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/production_provider.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/app_back_handler.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/status_badge.dart';

/// Production detail screen showing which olive batches are included
class ProductionDetailScreen extends StatefulWidget {
  final int productionId;

  const ProductionDetailScreen({super.key, required this.productionId});

  @override
  State<ProductionDetailScreen> createState() => _ProductionDetailScreenState();
}

class _ProductionDetailScreenState extends State<ProductionDetailScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProductionProvider>().clearSelectedProduction();
      }
    });
    super.dispose();
  }

  Future<void> _loadData() async {
    await context
        .read<ProductionProvider>()
        .loadProductionDetail(widget.productionId);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('dd.MM.yyyy HH:mm');

    return AppBackHandler(
      child: Scaffold(
        appBar: AppBar(
          title: Consumer<ProductionProvider>(
          builder: (context, provider, _) => Text(
            provider.selectedProduction?.productionNumber ?? 'Üretim Detayı',
          ),
        ),
        actions: [
          Consumer<ProductionProvider>(
            builder: (context, provider, _) {
              final production = provider.selectedProduction;
              // Only allow completing if InProgress or Planned
              final canComplete = production != null &&
                  (production.status == 1 || production.status == 0);
              if (!canComplete) return const SizedBox.shrink();
              return TextButton.icon(
                onPressed: () =>
                    context.push('/production/${widget.productionId}/complete'),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Tamamla'),
              );
            },
          ),
        ],
      ),
      body: Consumer<ProductionProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.selectedProduction == null) {
            return const LoadingWidget(message: 'Yükleniyor...');
          }

          if (provider.errorMessage != null &&
              provider.selectedProduction == null) {
            return AppErrorWidget(
              message: provider.errorMessage!,
              onRetry: _loadData,
            );
          }

          final production = provider.selectedProduction;
          if (production == null) {
            return const Center(child: Text('Üretim bulunamadı'));
          }

          final totalOliveKg = production.totalOliveKg;

          return RefreshIndicator(
            onRefresh: _loadData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary card
                  Card(
                    margin: const EdgeInsets.all(16),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                production.productionNumber,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              StatusBadge(
                                status: production.status,
                                isProduction: true,
                                large: true,
                              ),
                            ],
                          ),
                          const Divider(height: 32),

                          _InfoRow(
                            icon: Icons.calendar_today_outlined,
                            label: 'Üretim Tarihi',
                            value: dateFormat.format(production.productionDate),
                          ),
                          const SizedBox(height: 12),
                          _InfoRow(
                            icon: Icons.inventory_2_outlined,
                            label: 'Parti Sayısı',
                            value: '${production.itemCount} parti',
                          ),
                          const SizedBox(height: 12),

                          // Stats
                          Row(
                            children: [
                              Expanded(
                                child: _StatBox(
                                  label: 'Toplam Zeytin',
                                  value:
                                      '${production.totalOliveKg.toStringAsFixed(1)} kg',
                                  icon: Icons.scale,
                                  color: Colors.green,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _StatBox(
                                  label: 'Toplam Yağ',
                                  value: production.totalOilLiters > 0
                                      ? '${production.totalOilLiters.toStringAsFixed(1)} L'
                                      : '-',
                                  icon: Icons.water_drop,
                                  color: Colors.amber,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _StatBox(
                                  label: 'Verim',
                                  value: production.yieldPercentage > 0
                                      ? '%${production.yieldPercentage.toStringAsFixed(1)}'
                                      : '-',
                                  icon: Icons.trending_up,
                                  color:
                                      AppTheme.getProductionStatusColor(production.status),
                                ),
                              ),
                            ],
                          ),

                          if (production.notes != null &&
                              production.notes!.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            _InfoRow(
                              icon: Icons.notes_outlined,
                              label: 'Notlar',
                              value: production.notes!,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // Parties section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Üretime Giren Partiler',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  if (production.items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Parti bilgisi bulunamadı'),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: production.items.length,
                      itemBuilder: (context, index) {
                        final item = production.items[index];
                        final sharePercent = totalOliveKg > 0
                            ? (item.oliveWeightKg / totalOliveKg) * 100
                            : 0.0;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.person_outline,
                                      size: 18,
                                      color: theme.colorScheme.primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        item.customerName,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      item.oliveBatchNumber,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                        color: theme.colorScheme.outline,
                                        fontFamily: 'monospace',
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    _MiniStat(
                                      label: 'Zeytin',
                                      value:
                                          '${item.oliveWeightKg.toStringAsFixed(1)} kg',
                                    ),
                                    const SizedBox(width: 16),
                                    _MiniStat(
                                      label: 'Pay',
                                      value:
                                          '%${sharePercent.toStringAsFixed(1)}',
                                    ),
                                    if (item.oilProducedLiters > 0) ...[
                                      const SizedBox(width: 16),
                                      _MiniStat(
                                        label: 'Yağ',
                                        value:
                                            '${item.oilProducedLiters.toStringAsFixed(1)} L',
                                        highlight: true,
                                      ),
                                    ],
                                  ],
                                ),
                                // Share percentage bar
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: sharePercent / 100,
                                    minHeight: 6,
                                    backgroundColor:
                                        theme.colorScheme.surfaceContainerHighest,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      theme.colorScheme.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                  const SizedBox(height: 32),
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

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.outline),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
              Text(value, style: theme.textTheme.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatBox({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.outline,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _MiniStat({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.outline,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: highlight ? Colors.amber[800] : null,
          ),
        ),
      ],
    );
  }
}
