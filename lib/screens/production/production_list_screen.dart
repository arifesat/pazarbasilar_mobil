import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/production_provider.dart';
import '../../data/models/production_batch.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/app_back_handler.dart';
import '../../widgets/status_badge.dart';
import '../../core/theme/app_theme.dart';

/// Production list screen
class ProductionListScreen extends StatefulWidget {
  const ProductionListScreen({super.key});

  @override
  State<ProductionListScreen> createState() => _ProductionListScreenState();
}

class _ProductionListScreenState extends State<ProductionListScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await context.read<ProductionProvider>().loadProductions();
  }

  @override
  Widget build(BuildContext context) {
    return AppBackHandler(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Üretim'),
        ),
      body: Consumer<ProductionProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.productions.isEmpty) {
            return const LoadingWidget(message: 'Üretimler yükleniyor...');
          }

          if (provider.errorMessage != null && provider.productions.isEmpty) {
            return AppErrorWidget(
              message: provider.errorMessage!,
              onRetry: _loadData,
            );
          }

          final productions = provider.productions;

          if (productions.isEmpty) {
            return const EmptyStateWidget(
              title: 'Henüz üretim yok',
              subtitle: 'Üretim verileri burada listelenecek',
              icon: Icons.factory_outlined,
            );
          }

          return RefreshIndicator(
            onRefresh: _loadData,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 80),
              itemCount: productions.length,
              itemBuilder: (context, index) {
                final production = productions[index];
                return _ProductionCard(production: production);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/production/create'),
        icon: const Icon(Icons.add),
        label: const Text('Üretim Başlat'),
      ),
      ),
    );
  }
}

class _ProductionCard extends StatelessWidget {
  final ProductionBatch production;

  const _ProductionCard({required this.production});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('dd.MM.yyyy');
    final statusColor = AppTheme.getProductionStatusColor(production.status);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/production/${production.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.factory_outlined,
                        size: 20,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        production.productionNumber,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  StatusBadge(
                    status: production.status,
                    isProduction: true,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Date
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: theme.colorScheme.outline,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    dateFormat.format(production.productionDate),
                    style: theme.textTheme.bodyMedium,
                  ),
                  const Spacer(),
                  Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: theme.colorScheme.outline,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Stats row
              Row(
                children: [
                  Expanded(
                    child: _StatItem(
                      icon: Icons.scale,
                      label: 'Zeytin',
                      value: '${production.totalOliveKg.toStringAsFixed(0)} kg',
                      color: Colors.green,
                    ),
                  ),
                  Expanded(
                    child: _StatItem(
                      icon: Icons.water_drop,
                      label: 'Yağ',
                      value:
                          '${production.totalOilLiters.toStringAsFixed(1)} L',
                      color: Colors.amber,
                    ),
                  ),
                  Expanded(
                    child: _StatItem(
                      icon: Icons.trending_up,
                      label: 'Verim',
                      value:
                          '%${production.yieldPercentage.toStringAsFixed(1)}',
                      color: statusColor,
                    ),
                  ),
                ],
              ),

              // Item count
              if (production.itemCount > 0) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 16,
                      color: theme.colorScheme.outline,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${production.itemCount} parti işlendi',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],

              // Notes
              if (production.notes != null &&
                  production.notes!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.notes_outlined,
                      size: 16,
                      color: theme.colorScheme.outline,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        production.notes!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.outline,
          ),
        ),
      ],
    );
  }
}
