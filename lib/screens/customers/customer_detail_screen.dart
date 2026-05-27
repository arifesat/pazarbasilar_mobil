import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/customer_provider.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/app_back_handler.dart';
import '../../widgets/batch_card.dart';

/// Customer detail screen
class CustomerDetailScreen extends StatefulWidget {
  final int customerId;

  const CustomerDetailScreen({
    super.key,
    required this.customerId,
  });

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void deactivate() {
    // Widget tree'den çıkarken — context hâlâ canlı. Eski dispose() içinde
    // post-frame callback ile yapılıyordu; o noktada mounted=false olduğu
    // için clear hiç çalışmıyordu (sessiz no-op).
    context.read<CustomerProvider>().clearSelectedCustomer();
    super.deactivate();
  }

  Future<void> _loadData() async {
    await context.read<CustomerProvider>().loadCustomerDetail(widget.customerId);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');

    return AppBackHandler(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Müşteri Detay'),
        actions: [
          IconButton(
            icon: const Icon(Icons.assessment_outlined),
            tooltip: 'Detaylı Rapor',
            onPressed: () {
              context.push('/reports/customer/${widget.customerId}');
            },
          ),
          IconButton(
            icon: const Icon(Icons.add_box_outlined),
            tooltip: 'Yeni Teslimat',
            onPressed: () {
              context.push('/batches/create?customerId=${widget.customerId}');
            },
          ),
        ],
      ),
      body: Consumer<CustomerProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.selectedCustomer == null) {
            return const LoadingWidget(message: 'Yükleniyor...');
          }

          if (provider.errorMessage != null &&
              provider.selectedCustomer == null) {
            return AppErrorWidget(
              message: provider.errorMessage!,
              onRetry: _loadData,
            );
          }

          final customer = provider.selectedCustomer;
          if (customer == null) {
            return const EmptyStateWidget(
              title: 'Müşteri bulunamadı',
              icon: Icons.person_off,
            );
          }

          return RefreshIndicator(
            onRefresh: _loadData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Customer info card
                  Card(
                    margin: const EdgeInsets.all(16),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Name and avatar
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundColor:
                                    theme.colorScheme.primaryContainer,
                                child: Text(
                                  customer.fullName.isNotEmpty
                                      ? customer.fullName[0].toUpperCase()
                                      : '?',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color:
                                        theme.colorScheme.onPrimaryContainer,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      customer.fullName,
                                      style:
                                          theme.textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      customer.maskedTcKimlik,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 32),

                          // Contact info
                          _buildInfoRow(
                            context,
                            Icons.phone_outlined,
                            'Telefon',
                            customer.phone,
                          ),
                          const SizedBox(height: 12),
                          _buildInfoRow(
                            context,
                            Icons.location_on_outlined,
                            'Adres',
                            customer.address,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Stats cards
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.inventory_2,
                            label: 'Toplam Parti',
                            value: '${customer.totalBatches}',
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.scale,
                            label: 'Toplam Zeytin',
                            value: '${customer.totalOliveKg.toStringAsFixed(0)} kg',
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.water_drop,
                            label: 'Toplam Yağ',
                            value: '${customer.totalOilLiters.toStringAsFixed(1)} L',
                            color: Colors.amber,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.payments,
                            label: 'Ödenen',
                            value: currencyFormat.format(customer.totalCashPaid),
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Batches list
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Zeytin Partileri',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  if (customer.oliveBatches.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(
                        child: Text('Henüz zeytin teslimi yok'),
                      ),
                    )
                  else
                    ...customer.oliveBatches.map((batch) {
                      return BatchCard(
                        batch: batch,
                        showCustomer: false,
                        onTap: () => context.push('/batches/${batch.id}'),
                      );
                    }),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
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
              Text(
                value,
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
