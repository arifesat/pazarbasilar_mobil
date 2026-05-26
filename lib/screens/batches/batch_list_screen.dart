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
  const BatchListScreen({super.key});

  @override
  State<BatchListScreen> createState() => _BatchListScreenState();
}

class _BatchListScreenState extends State<BatchListScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    // Switched from loadBatches() (returns the entire table) to the paged
    // endpoint — keeps memory bounded as the dataset grows. Local filter
    // (status chips, search) still runs client-side on whatever pages have
    // been fetched so far; _onScroll fetches the next page on demand.
    await context.read<BatchProvider>().loadBatchesPaged(reset: true);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    // Trigger ~300px before the end so the spinner shows while the next
    // page is in flight (smoother than waiting until pixel-perfect bottom).
    if (position.pixels >= position.maxScrollExtent - 300) {
      context.read<BatchProvider>().loadMoreBatches();
    }
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        final provider = context.read<BatchProvider>();
        provider.setSearchQuery('');
        // Search'i kapatınca filtreyi temizleyip sayfa 1'i yeniden çek.
        provider.loadBatchesPaged(reset: true);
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
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: 'Parti ara... (Enter)',
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  // Sadece state'i güncelle — her karakter sunucuya
                  // çarpmasın. Reload sadece Enter / onSubmitted'da.
                  context.read<BatchProvider>().setSearchQuery(value);
                },
                onSubmitted: (_) {
                  context.read<BatchProvider>().loadBatchesPaged(reset: true);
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

                // Extra trailing slot holds either the "loading next page"
                // spinner or the "all loaded" hint, so the user always sees
                // why scrolling stopped producing new rows.
                final hasFooter = provider.hasMore || provider.isLoadingMore;
                return RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: batches.length + (hasFooter ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= batches.length) {
                        if (provider.isLoadingMore) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        return const SizedBox.shrink();
                      }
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
