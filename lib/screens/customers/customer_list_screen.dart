import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/customer_provider.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/app_back_handler.dart';
import '../../widgets/customer_card.dart';

/// Customer list screen
class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  final _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    await context.read<CustomerProvider>().loadCustomers();
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        context.read<CustomerProvider>().clearSearch();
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
                  hintText: 'Müşteri ara...',
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  context.read<CustomerProvider>().setSearchQuery(value);
                },
              )
            : const Text('Müşteriler'),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: _toggleSearch,
          ),
        ],
      ),
      body: Consumer<CustomerProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.customers.isEmpty) {
            return const LoadingWidget(message: 'Müşteriler yükleniyor...');
          }

          if (provider.errorMessage != null && provider.customers.isEmpty) {
            return AppErrorWidget(
              message: provider.errorMessage!,
              onRetry: _loadData,
            );
          }

          final customers = provider.filteredCustomers;

          if (customers.isEmpty) {
            if (provider.searchQuery.isNotEmpty) {
              return EmptyStateWidget(
                title: 'Sonuç bulunamadı',
                subtitle: '"${provider.searchQuery}" ile eşleşen müşteri yok',
                icon: Icons.search_off,
              );
            }
            return const EmptyStateWidget(
              title: 'Henüz müşteri yok',
              subtitle: 'Müşteriler burada listelenecek',
              icon: Icons.people_outline,
            );
          }

          return RefreshIndicator(
            onRefresh: _loadData,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: customers.length,
              itemBuilder: (context, index) {
                final customer = customers[index];
                return CustomerCard(
                  customer: customer,
                  onTap: () => context.push('/customers/${customer.id}'),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          if (!(authProvider.user?.isAdmin ?? false)) {
            return const SizedBox.shrink();
          }

          return FloatingActionButton.extended(
            onPressed: () => context.push('/customers/create'),
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Yeni Müşteri'),
          );
        },
      ),
      ),
    );
  }
}
