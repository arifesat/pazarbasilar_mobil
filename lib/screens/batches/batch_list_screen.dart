import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/batch_provider.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/app_back_handler.dart';
import '../../widgets/batch_card.dart';
import '../../widgets/status_badge.dart';

/// Batch list screen
class BatchListScreen extends StatefulWidget {
  final int? initialStatus;

  const BatchListScreen({
    super.key,
    this.initialStatus,
  });

  @override
  State<BatchListScreen> createState() => _BatchListScreenState();
}

class _BatchListScreenState extends State<BatchListScreen> {
  final _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    context.read<BatchProvider>().setStatusFilter(widget.initialStatus);
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    await context.read<BatchProvider>().loadBatches();
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        context.read<BatchProvider>().setSearchQuery('');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppBackHandler(
      child: Scaffold(
        appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Parti ara...',
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  context.read<BatchProvider>().setSearchQuery(value);
                },
              )
            : const Text('Zeytin Partileri'),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: _toggleSearch,
          ),
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: 'Barkod Tara',
            onPressed: () => context.push('/scanner'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Status filter chips
          Consumer<BatchProvider>(
            builder: (context, provider, _) {
              return StatusChips(
                selectedStatus: provider.statusFilter,
                onStatusChanged: (status) {
                  provider.setStatusFilter(status);
                },
              );
            },
          ),
          const SizedBox(height: 8),

          // Batch list
          Expanded(
            child: Consumer<BatchProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading && provider.batches.isEmpty) {
                  return const LoadingWidget(message: 'Partiler yükleniyor...');
                }

                if (provider.errorMessage != null && provider.batches.isEmpty) {
                  return AppErrorWidget(
                    message: provider.errorMessage!,
                    onRetry: _loadData,
                  );
                }

                final batches = provider.filteredBatches;

                if (batches.isEmpty) {
                  if (provider.searchQuery.isNotEmpty ||
                      provider.statusFilter != null) {
                    return const EmptyStateWidget(
                      title: 'Sonuç bulunamadı',
                      subtitle: 'Filtreleri değiştirmeyi deneyin',
                      icon: Icons.search_off,
                    );
                  }
                  return const EmptyStateWidget(
                    title: 'Henüz parti yok',
                    subtitle: 'Yeni teslimat eklemek için + butonuna tıklayın',
                    icon: Icons.inventory_2_outlined,
                  );
                }

                return RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: batches.length,
                    itemBuilder: (context, index) {
                      final batch = batches[index];
                      return BatchCard(
                        batch: batch,
                        onTap: () => context.push('/batches/${batch.id}'),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push('/batches/create'),
          icon: const Icon(Icons.add),
          label: const Text('Yeni Teslimat'),
        ),
      ),
    );
  }
}
