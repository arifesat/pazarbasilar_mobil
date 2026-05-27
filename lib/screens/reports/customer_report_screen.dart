import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../data/services/api_service.dart';
import '../../data/services/report_service.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/app_back_handler.dart';

/// Per-customer aggregation report — total batches / olive / oil / yield /
/// payments over a selectable date range. The screen consumes the raw JSON
/// map from ReportService.getCustomerReport so backend can keep adding
/// fields without forcing a model change here.
class CustomerReportScreen extends StatefulWidget {
  final int customerId;
  const CustomerReportScreen({super.key, required this.customerId});

  @override
  State<CustomerReportScreen> createState() => _CustomerReportScreenState();
}

class _CustomerReportScreenState extends State<CustomerReportScreen> {
  late ReportService _reportService;
  Future<Map<String, dynamic>?>? _future;
  // Default window: this calendar year.
  DateTime _startDate = DateTime(DateTime.now().year, 1, 1);
  DateTime _endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _reportService = ReportService(context.read<ApiService>());
    _reload();
  }

  void _reload() {
    setState(() {
      _future = _reportService.getCustomerReport(
        widget.customerId,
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

  num _readNum(Map<String, dynamic> json, String pascal, String camel) =>
      (json[pascal] ?? json[camel] ?? 0) as num;

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('dd.MM.yyyy');
    final currency = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');

    return AppBackHandler(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Müşteri Raporu'),
          actions: [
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
              child: FutureBuilder<Map<String, dynamic>?>(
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
                  if (data == null) {
                    return const Center(child: Text('Veri yok'));
                  }

                  final totalBatches = _readNum(data, 'TotalBatches', 'totalBatches').toInt();
                  final totalOlive = _readNum(data, 'TotalOliveKg', 'totalOliveKg').toDouble();
                  final totalOil = _readNum(data, 'TotalOilLiters', 'totalOilLiters').toDouble();
                  final avgYield = _readNum(data, 'AverageYield', 'averageYield').toDouble();
                  final totalCash = _readNum(data, 'TotalCashPaid', 'totalCashPaid').toDouble();
                  final totalOilPaid = _readNum(data, 'TotalOilPaid', 'totalOilPaid').toDouble();

                  return RefreshIndicator(
                    onRefresh: () async => _reload(),
                    child: ListView(
                      padding: const EdgeInsets.all(12),
                      children: [
                        _MetricCard(
                          icon: Icons.inventory_2,
                          label: 'Toplam Parti',
                          value: '$totalBatches',
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 8),
                        _MetricCard(
                          icon: Icons.scale,
                          label: 'Toplam Zeytin',
                          value: '${totalOlive.toStringAsFixed(1)} kg',
                          color: Colors.green,
                        ),
                        const SizedBox(height: 8),
                        _MetricCard(
                          icon: Icons.water_drop,
                          label: 'Toplam Yağ',
                          value: '${totalOil.toStringAsFixed(2)} L',
                          color: Colors.amber,
                        ),
                        const SizedBox(height: 8),
                        _MetricCard(
                          icon: Icons.show_chart,
                          label: 'Ortalama Verim',
                          value: '%${avgYield.toStringAsFixed(2)}',
                          color: Colors.purple,
                        ),
                        const SizedBox(height: 8),
                        _MetricCard(
                          icon: Icons.payments,
                          label: 'Nakit Ödeme',
                          value: currency.format(totalCash),
                          color: Colors.blue,
                        ),
                        const SizedBox(height: 8),
                        _MetricCard(
                          icon: Icons.opacity,
                          label: 'Yağ Payı (L)',
                          value: '${totalOilPaid.toStringAsFixed(2)} L',
                          color: Colors.brown,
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

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color, size: 28),
        title: Text(label),
        trailing: Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
      ),
    );
  }
}
