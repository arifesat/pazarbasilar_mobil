import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../data/models/yield_analysis.dart';
import '../../data/services/api_service.dart';
import '../../data/services/report_download_service.dart';
import '../../data/services/report_service.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/app_back_handler.dart';

/// Yield analysis report — average / min / max yield % over a selectable date
/// range plus a per-day breakdown table. Defaults to "this month".
class YieldAnalysisScreen extends StatefulWidget {
  const YieldAnalysisScreen({super.key});

  @override
  State<YieldAnalysisScreen> createState() => _YieldAnalysisScreenState();
}

class _YieldAnalysisScreenState extends State<YieldAnalysisScreen> {
  late ReportService _reportService;
  Future<YieldAnalysis?>? _future;
  DateTime _startDate = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _reportService = ReportService(context.read<ApiService>());
    _reload();
  }

  void _reload() {
    setState(() {
      _future = _reportService.getYieldAnalysis(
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

  Future<void> _downloadMonthlyPdf() async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(const SnackBar(content: Text('PDF hazırlanıyor...')));
    try {
      // Use the end-date's month — the user is usually looking at the
      // current/most-recent month.
      final bytes = await _reportService.downloadMonthlyPdf(
        _endDate.year,
        _endDate.month,
      );
      if (bytes == null) {
        messenger.showSnackBar(const SnackBar(content: Text('PDF üretilemedi.')));
        return;
      }
      await ReportDownloadService.saveAndShare(
        bytes: bytes,
        fileName: 'aylik-rapor-${_endDate.year}-${_endDate.month.toString().padLeft(2, '0')}.pdf',
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('PDF indirme hatası: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('dd.MM.yyyy');

    return AppBackHandler(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Verim Analizi'),
          actions: [
            IconButton(
              icon: const Icon(Icons.picture_as_pdf_outlined),
              tooltip: 'Aylık Rapor PDF',
              onPressed: _downloadMonthlyPdf,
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
              child: FutureBuilder<YieldAnalysis?>(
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
                  if (data == null || data.totalProductions == 0) {
                    return const EmptyStateWidget(
                      title: 'Bu aralıkta üretim yok',
                      subtitle: 'Tarih aralığını genişletmeyi deneyin',
                      icon: Icons.analytics_outlined,
                    );
                  }
                  return _YieldBody(data: data);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _YieldBody extends StatelessWidget {
  final YieldAnalysis data;
  const _YieldBody({required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFmt = DateFormat('dd.MM.yyyy');
    final pctFmt = NumberFormat('0.00');

    return RefreshIndicator(
      onRefresh: () async {
        (context.findAncestorStateOfType<_YieldAnalysisScreenState>())?._reload();
      },
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: 'Ortalama',
                  value: '%${pctFmt.format(data.averageYield)}',
                  color: theme.colorScheme.primary,
                  icon: Icons.show_chart,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatTile(
                  label: 'En Düşük',
                  value: '%${pctFmt.format(data.minYield)}',
                  color: Colors.orange,
                  icon: Icons.south,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatTile(
                  label: 'En Yüksek',
                  value: '%${pctFmt.format(data.maxYield)}',
                  color: Colors.green,
                  icon: Icons.north,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _kv('Toplam Üretim', '${data.totalProductions}'),
                  _kv('Toplam Zeytin', '${data.totalOliveKg.toStringAsFixed(1)} kg'),
                  _kv('Toplam Yağ', '${data.totalOilLiters.toStringAsFixed(2)} L'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Günlük Detay', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          ...data.yieldByDate.map((d) => Card(
                child: ListTile(
                  title: Text(dateFmt.format(d.date)),
                  subtitle: Text(
                      '${d.oliveKg.toStringAsFixed(1)} kg → ${d.oilLiters.toStringAsFixed(2)} L'),
                  trailing: Text(
                    '%${pctFmt.format(d.yieldPct)}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              )),
        ],
      ),
    );
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(k),
            Text(v, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      );
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    )),
          ],
        ),
      ),
    );
  }
}
