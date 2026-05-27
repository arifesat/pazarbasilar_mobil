import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../data/models/payment.dart';
import '../../data/services/api_service.dart';
import '../../data/services/payment_service.dart';
import '../../data/services/report_download_service.dart';
import '../../data/services/report_service.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/app_back_handler.dart';

/// Payment aggregation screen — counts + cash/oil totals over a selectable
/// date range. Defaults to "this month".
class PaymentSummaryScreen extends StatefulWidget {
  const PaymentSummaryScreen({super.key});

  @override
  State<PaymentSummaryScreen> createState() => _PaymentSummaryScreenState();
}

class _PaymentSummaryScreenState extends State<PaymentSummaryScreen> {
  late PaymentService _paymentService;
  Future<PaymentSummary?>? _future;
  DateTime _startDate = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _paymentService = PaymentService(context.read<ApiService>());
    _reload();
  }

  void _reload() {
    setState(() {
      _future = _paymentService.getSummary(
        startDate: _startDate,
        endDate: _endDate,
      );
    });
  }

  Future<void> _pickRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
      locale: const Locale('tr', 'TR'),
    );
    if (picked != null) {
      _startDate = picked.start;
      _endDate = picked.end;
      _reload();
    }
  }

  Future<void> _downloadDailyExcel() async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(const SnackBar(content: Text('Excel hazırlanıyor...')));
    try {
      final reportService = ReportService(context.read<ApiService>());
      // End-date'in günü — kullanıcı en son baktığı günün özetini ister.
      final bytes = await reportService.downloadDailyExcel(_endDate);
      if (bytes == null) {
        messenger.showSnackBar(const SnackBar(content: Text('Excel üretilemedi.')));
        return;
      }
      final iso = _endDate.toIso8601String().split('T').first;
      await ReportDownloadService.saveAndShare(
        bytes: bytes,
        fileName: 'gunluk-uretim-$iso.xlsx',
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Excel indirme hatası: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('dd.MM.yyyy');
    final currency = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');

    return AppBackHandler(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Ödeme Özeti'),
          actions: [
            IconButton(
              icon: const Icon(Icons.file_download_outlined),
              tooltip: 'Günlük Üretim Excel',
              onPressed: _downloadDailyExcel,
            ),
            IconButton(
              icon: const Icon(Icons.date_range),
              tooltip: 'Tarih aralığı',
              onPressed: _pickRange,
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_today,
                      size: 16, color: Theme.of(context).colorScheme.outline),
                  const SizedBox(width: 8),
                  Text(
                    '${dateFmt.format(_startDate)}  →  ${dateFmt.format(_endDate)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<PaymentSummary?>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const LoadingWidget(message: 'Veriler hazırlanıyor...');
                  }
                  if (snapshot.hasError) {
                    return AppErrorWidget(
                      message: snapshot.error.toString(),
                      onRetry: _reload,
                    );
                  }
                  final data = snapshot.data;
                  if (data == null || data.totalPayments == 0) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('Bu aralıkta ödeme yok'),
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async => _reload(),
                    child: ListView(
                      padding: const EdgeInsets.all(12),
                      children: [
                        Row(
                          children: [
                            Expanded(child: _Tile(
                              icon: Icons.receipt_long,
                              label: 'Toplam Ödeme',
                              value: '${data.totalPayments}',
                              color: Theme.of(context).colorScheme.primary,
                            )),
                            const SizedBox(width: 8),
                            Expanded(child: _Tile(
                              icon: Icons.payments,
                              label: 'Nakit',
                              value: '${data.cashPayments}',
                              color: Colors.blue,
                            )),
                            const SizedBox(width: 8),
                            Expanded(child: _Tile(
                              icon: Icons.opacity,
                              label: 'Yağ Payı',
                              value: '${data.oilSharePayments}',
                              color: Colors.amber,
                            )),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Card(
                          child: ListTile(
                            leading: Icon(Icons.payments, color: Colors.blue, size: 28),
                            title: const Text('Toplam Nakit Tutar'),
                            trailing: Text(
                              currency.format(data.totalCashAmount),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                        ),
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.water_drop, color: Colors.brown, size: 28),
                            title: const Text('Tesise Kalan Yağ'),
                            trailing: Text(
                              '${data.totalFacilityOilLiters.toStringAsFixed(2)} L',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.brown,
                              ),
                            ),
                          ),
                        ),
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.water_drop_outlined, color: Colors.green, size: 28),
                            title: const Text('Müşteriye Verilen Yağ'),
                            trailing: Text(
                              '${data.totalCustomerOilLiters.toStringAsFixed(2)} L',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _Tile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold, color: color,
            )),
          ],
        ),
      ),
    );
  }
}
