import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../data/services/api_service.dart';
import '../../data/services/report_download_service.dart';
import '../../data/services/report_service.dart';
import '../../providers/auth_provider.dart';
import '../../providers/batch_provider.dart';
import '../../data/models/olive_batch.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/app_back_handler.dart';
import '../../widgets/status_badge.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../payments/payment_create_sheet.dart';

/// Batch detail screen with status history
class BatchDetailScreen extends StatefulWidget {
  final int batchId;

  const BatchDetailScreen({
    super.key,
    required this.batchId,
  });

  @override
  State<BatchDetailScreen> createState() => _BatchDetailScreenState();
}

class _BatchDetailScreenState extends State<BatchDetailScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void deactivate() {
    // Widget tree'den çıkarken — context hâlâ canlı, provider state'ini
    // güvenle temizleyebiliriz. Eski kod dispose() içinde post-frame callback
    // ile yapıyordu; dispose çağrıldığında mounted=false olduğu için clear
    // hiç çalışmıyordu (sessiz no-op).
    context.read<BatchProvider>().clearSelectedBatch();
    super.deactivate();
  }

  Future<void> _loadData() async {
    await context.read<BatchProvider>().loadBatchDetail(widget.batchId);
  }

  Future<void> _downloadReceiptPdf() async {
    final messenger = ScaffoldMessenger.of(context);
    final batch = context.read<BatchProvider>().selectedBatch;
    if (batch == null) return;

    messenger.showSnackBar(const SnackBar(content: Text('PDF hazırlanıyor...')));
    try {
      final reportService = ReportService(context.read<ApiService>());
      final bytes = await reportService.downloadBatchReceiptPdf(batch.id);
      if (bytes == null) {
        messenger.showSnackBar(const SnackBar(content: Text('PDF üretilemedi.')));
        return;
      }
      await ReportDownloadService.saveAndShare(
        bytes: bytes,
        fileName: 'kabul-fisi-${batch.batchNumber}.pdf',
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('PDF indirme hatası: $e')));
    }
  }

  void _showPaymentSheet() {
    final batch = context.read<BatchProvider>().selectedBatch;
    if (batch == null) return;

    // Defense-in-depth: UI hides the button for non-Admin already, but if
    // the role changes between login and now (token refresh, role bump),
    // bail out with a SnackBar instead of opening a sheet that will 403.
    if (!context.read<AuthProvider>().isAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ödeme oluşturma yetkisi yalnızca Admin kullanıcılar içindir.')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => PaymentCreateSheet(
        oliveBatchId: batch.id,
        oliveWeightKg: batch.oliveWeightKg,
        oilProducedLiters: batch.oilProducedLiters,
        customerName: batch.customerName,
      ),
    );
  }

  void _showAddOliveDialog() {
    final provider = context.read<BatchProvider>();
    final batch = provider.selectedBatch;
    if (batch == null) return;

    final addKgController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Zeytin Ekle'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mevcut miktar: ${batch.oliveWeightKg.toStringAsFixed(1)} kg',
                style: Theme.of(ctx).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: addKgController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Eklenecek miktar (kg)',
                  suffixText: 'kg',
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Miktar giriniz';
                  final val = double.tryParse(v.replaceAll(',', '.'));
                  if (val == null || val <= 0) return 'Geçerli bir miktar giriniz';
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final added = double.parse(
                addKgController.text.replaceAll(',', '.'),
              );
              final newTotal = batch.oliveWeightKg + added;
              Navigator.pop(ctx);
              final errorColor = Theme.of(context).colorScheme.error;
              final success = await provider.updateBatchWeight(
                widget.batchId,
                newTotal,
              );
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? '${added.toStringAsFixed(1)} kg eklendi. Yeni toplam: ${newTotal.toStringAsFixed(1)} kg'
                          : 'Güncelleme başarısız: ${provider.errorMessage ?? ''}',
                    ),
                    backgroundColor: success ? null : errorColor,
                  ),
                );
              }
            },
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
  }

  void _showStatusUpdateDialog() {
    final provider = context.read<BatchProvider>();
    final batch = provider.selectedBatch;
    if (batch == null) return;

    final messenger = ScaffoldMessenger.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => _StatusUpdateSheet(
        currentStatus: batch.status,
        onStatusSelected: (newStatus, notes) async {
          Navigator.pop(sheetContext);
          final success = await provider.updateBatchStatus(
            widget.batchId,
            newStatus,
            notes: notes,
          );
          if (success && mounted) {
            messenger.showSnackBar(
              const SnackBar(content: Text('Durum güncellendi')),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('dd.MM.yyyy HH:mm');

    return AppBackHandler(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Parti Detayı'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            tooltip: 'Kabul Fişi PDF',
            onPressed: _downloadReceiptPdf,
          ),
          // Payment endpoints require Admin role on the backend
          // ([Authorize(Roles="Admin")] on PaymentsController). Hiding the
          // button for non-Admin users avoids the "tap → fill form → 403"
          // dead end. _showPaymentSheet does a defensive re-check.
          Consumer2<BatchProvider, AuthProvider>(
            builder: (context, provider, auth, _) {
              final batch = provider.selectedBatch;
              final canPay = batch != null &&
                  !batch.hasPayment &&
                  (batch.status == 2 || batch.status == 3) && // Completed or ReadyForDelivery
                  auth.isAdmin;
              if (canPay) {
                return TextButton.icon(
                  onPressed: _showPaymentSheet,
                  icon: const Icon(Icons.payments_outlined),
                  label: const Text('Ödeme Yap'),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Durum Güncelle',
            onPressed: _showStatusUpdateDialog,
          ),
        ],
      ),
      body: Consumer<BatchProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.selectedBatch == null) {
            return const LoadingWidget(message: 'Yükleniyor...');
          }

          if (provider.errorMessage != null &&
              provider.selectedBatch == null) {
            return AppErrorWidget(
              message: provider.errorMessage!,
              onRetry: _loadData,
            );
          }

          final batch = provider.selectedBatch;
          if (batch == null) {
            return const EmptyStateWidget(
              title: 'Parti bulunamadı',
              icon: Icons.inventory_2_outlined,
            );
          }

          return RefreshIndicator(
            onRefresh: _loadData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Main info card
                  Card(
                    margin: const EdgeInsets.all(16),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Batch number and status
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                batch.batchNumber,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              StatusBadge(status: batch.status, large: true),
                            ],
                          ),
                          const Divider(height: 32),

                          // Customer
                          _buildInfoRow(
                            context,
                            Icons.person_outline,
                            'Müşteri',
                            batch.customerName,
                            onTap: () =>
                                context.push('/customers/${batch.customerId}'),
                          ),
                          const SizedBox(height: 16),

                          // Weight
                          _buildInfoRow(
                            context,
                            Icons.scale_outlined,
                            'Zeytin Miktarı',
                            '${batch.oliveWeightKg.toStringAsFixed(1)} kg',
                          ),
                          const SizedBox(height: 16),

                          // Delivery date
                          _buildInfoRow(
                            context,
                            Icons.calendar_today_outlined,
                            'Teslim Tarihi',
                            dateFormat.format(batch.deliveryDate),
                          ),

                          // Oil produced (if available)
                          if (batch.oilProducedLiters != null) ...[
                            const SizedBox(height: 16),
                            _buildInfoRow(
                              context,
                              Icons.water_drop_outlined,
                              'Üretilen Yağ',
                              '${batch.oilProducedLiters!.toStringAsFixed(1)} L (%${batch.yieldPercentage?.toStringAsFixed(1)} verim)',
                            ),
                          ],

                          // Notes
                          if (batch.notes != null &&
                              batch.notes!.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            _buildInfoRow(
                              context,
                              Icons.notes_outlined,
                              'Notlar',
                              batch.notes!,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // Barcode section
                  Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.qr_code,
                            size: 40,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Barkod',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.outline,
                                  ),
                                ),
                                Text(
                                  batch.barcodeData,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Payment info (if available)
                  if (batch.payment != null) ...[
                    const SizedBox(height: 16),
                    _buildPaymentCard(context, batch.payment!),
                  ],

                  // Status history
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Durum Geçmişi',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildStatusTimeline(context, batch.statusHistory),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: Consumer<BatchProvider>(
        builder: (context, provider, _) {
          final isWaiting = provider.selectedBatch?.status == 0;
          if (isWaiting) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FloatingActionButton.small(
                  heroTag: 'add_olive',
                  onPressed: _showAddOliveDialog,
                  tooltip: 'Zeytin Ekle',
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.extended(
                  heroTag: 'update_status',
                  onPressed: _showStatusUpdateDialog,
                  icon: const Icon(Icons.update),
                  label: const Text('Durumu Güncelle'),
                ),
              ],
            );
          }
          return FloatingActionButton.extended(
            heroTag: 'update_status',
            onPressed: _showStatusUpdateDialog,
            icon: const Icon(Icons.update),
            label: const Text('Durumu Güncelle'),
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
    String value, {
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      child: Row(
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
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        value,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                    if (onTap != null)
                      Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: theme.colorScheme.outline,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard(BuildContext context, payment) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.3),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.payments, color: theme.colorScheme.secondary),
                const SizedBox(width: 8),
                Text(
                  'Ödeme Bilgisi',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.secondary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    payment.paymentTypeDisplayName,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (payment.isCash) ...[
              Text('Tutar: ${currencyFormat.format(payment.cashAmount)}'),
              Text(
                  'Kg Başına: ${currencyFormat.format(payment.pricePerKg)}'),
            ] else ...[
              Text(
                  'Yağ Payı: %${payment.oilSharePercentage.toStringAsFixed(1)}'),
              Text(
                  'Tesise Kalan: ${payment.facilityShareLiters.toStringAsFixed(1)} L'),
              Text(
                  'Müşteriye Verilen: ${payment.oilAmountLiters.toStringAsFixed(1)} L'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusTimeline(
    BuildContext context,
    List<BatchStatusHistory> history,
  ) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('dd.MM.yyyy HH:mm');

    if (history.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Henüz geçmiş yok'),
      );
    }

    // Sort by date descending (newest first)
    final sortedHistory = List<BatchStatusHistory>.from(history)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: sortedHistory.length,
      itemBuilder: (context, index) {
        final item = sortedHistory[index];
        final isLast = index == sortedHistory.length - 1;
        final color = AppTheme.getBatchStatusColor(item.newStatus);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Timeline indicator
            Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 50,
                    color: theme.colorScheme.outlineVariant,
                  ),
              ],
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          item.newStatusDisplayName,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          dateFormat.format(item.createdAt),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                    if (item.changedByUserName != null)
                      Text(
                        'Değiştiren: ${item.changedByUserName}',
                        style: theme.textTheme.bodySmall,
                      ),
                    if (item.notes != null && item.notes!.isNotEmpty)
                      Text(
                        item.notes!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
        },
    );
  }
}

/// Bottom sheet for status update
class _StatusUpdateSheet extends StatefulWidget {
  final int currentStatus;
  final Function(int status, String? notes) onStatusSelected;

  const _StatusUpdateSheet({
    required this.currentStatus,
    required this.onStatusSelected,
  });

  @override
  State<_StatusUpdateSheet> createState() => _StatusUpdateSheetState();
}

class _StatusUpdateSheetState extends State<_StatusUpdateSheet> {
  int? _selectedStatus;
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Durum Güncelle',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Yeni durum seçin:',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),

            // Status options
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.batchStatusNames.entries.map((entry) {
                final isSelected = _selectedStatus == entry.key;
                final isCurrent = widget.currentStatus == entry.key;
                final color = AppTheme.getBatchStatusColor(entry.key);

                return ChoiceChip(
                  label: Text(entry.value),
                  selected: isSelected,
                  selectedColor: color.withValues(alpha: 0.3),
                  labelStyle: TextStyle(
                    color: isSelected ? color : null,
                    fontWeight: isSelected ? FontWeight.bold : null,
                  ),
                  avatar: isCurrent
                      ? Icon(Icons.check_circle, size: 18, color: color)
                      : null,
                  onSelected: (_) {
                    setState(() {
                      _selectedStatus = entry.key;
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            // Notes field
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Not (opsiyonel)',
                hintText: 'Durum değişikliği hakkında not ekleyin',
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
                  child: FilledButton(
                    onPressed: _selectedStatus != null
                        ? () {
                            widget.onStatusSelected(
                              _selectedStatus!,
                              _notesController.text.isNotEmpty
                                  ? _notesController.text
                                  : null,
                            );
                          }
                        : null,
                    child: const Text('Güncelle'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
