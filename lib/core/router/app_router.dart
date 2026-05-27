import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/home/dashboard_screen.dart';
import '../../screens/customers/customer_list_screen.dart';
import '../../screens/customers/customer_detail_screen.dart';
import '../../screens/batches/batch_list_screen.dart';
import '../../screens/batches/batch_detail_screen.dart';
import '../../screens/batches/batch_create_screen.dart';
import '../../screens/scanner/barcode_scanner_screen.dart';
import '../../screens/production/production_list_screen.dart';
import '../../screens/production/production_create_screen.dart';
import '../../screens/production/production_detail_screen.dart';
import '../../screens/production/production_complete_screen.dart';
import '../../screens/reports/yield_analysis_screen.dart';
import '../../screens/reports/customer_report_screen.dart';
import '../../screens/reports/payment_summary_screen.dart';

/// Application router configuration
class AppRouter {
  AppRouter._();

  /// Routes that require the Admin role. Add new admin-only paths here to
  /// have them automatically guarded by the redirect below.
  /// Matched with .startsWith(), so '/users' covers '/users/42' too.
  static const _adminOnlyPaths = <String>{
    // '/users', // FAZ 13b: kullanıcı yönetimi ekranı geldiğinde aç
    // '/reports/exports',
  };

  static GoRouter router(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: '/login',
      refreshListenable: authProvider,
      redirect: (context, state) {
        final isLoggedIn = authProvider.isAuthenticated;
        final isLoggingIn = state.matchedLocation == '/login';

        // If not logged in and not on login page, redirect to login
        if (!isLoggedIn && !isLoggingIn) {
          return '/login';
        }

        // If logged in and on login page, redirect to dashboard
        if (isLoggedIn && isLoggingIn) {
          return '/dashboard';
        }

        // Role-based guard: admin-only paths bounce non-admins to dashboard.
        if (isLoggedIn && !authProvider.isAdmin) {
          final blocked = _adminOnlyPaths.any(
            (p) => state.matchedLocation.startsWith(p),
          );
          if (blocked) {
            return '/dashboard';
          }
        }

        return null;
      },
      routes: [
        // Login
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) => const LoginScreen(),
        ),

        // Dashboard
        GoRoute(
          path: '/dashboard',
          name: 'dashboard',
          builder: (context, state) => const DashboardScreen(),
        ),

        // Customers
        GoRoute(
          path: '/customers',
          name: 'customers',
          builder: (context, state) => const CustomerListScreen(),
          routes: [
            GoRoute(
              path: ':id',
              name: 'customer-detail',
              builder: (context, state) {
                final id = int.parse(state.pathParameters['id']!);
                return CustomerDetailScreen(customerId: id);
              },
            ),
          ],
        ),

        // Batches
        GoRoute(
          path: '/batches',
          name: 'batches',
          builder: (context, state) => const BatchListScreen(),
          routes: [
            GoRoute(
              path: 'create',
              name: 'batch-create',
              builder: (context, state) {
                final customerId = state.uri.queryParameters['customerId'];
                return BatchCreateScreen(
                  preselectedCustomerId:
                      customerId != null ? int.tryParse(customerId) : null,
                );
              },
            ),
            GoRoute(
              path: ':id',
              name: 'batch-detail',
              builder: (context, state) {
                final id = int.parse(state.pathParameters['id']!);
                return BatchDetailScreen(batchId: id);
              },
            ),
          ],
        ),

        // Scanner
        GoRoute(
          path: '/scanner',
          name: 'scanner',
          builder: (context, state) => const BarcodeScannerScreen(),
        ),

        // Reports
        GoRoute(
          path: '/reports/yield-analysis',
          name: 'yield-analysis',
          builder: (context, state) => const YieldAnalysisScreen(),
        ),
        GoRoute(
          path: '/reports/customer/:id',
          name: 'customer-report',
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return CustomerReportScreen(customerId: id);
          },
        ),
        GoRoute(
          path: '/reports/payment-summary',
          name: 'payment-summary',
          builder: (context, state) => const PaymentSummaryScreen(),
        ),

        // Production
        GoRoute(
          path: '/production',
          name: 'production',
          builder: (context, state) => const ProductionListScreen(),
          routes: [
            GoRoute(
              path: 'create',
              name: 'production-create',
              builder: (context, state) => const ProductionCreateScreen(),
            ),
            GoRoute(
              path: ':id',
              name: 'production-detail',
              builder: (context, state) {
                final id = int.parse(state.pathParameters['id']!);
                return ProductionDetailScreen(productionId: id);
              },
              routes: [
                GoRoute(
                  path: 'complete',
                  name: 'production-complete',
                  builder: (context, state) {
                    final id = int.parse(state.pathParameters['id']!);
                    return ProductionCompleteScreen(productionId: id);
                  },
                ),
              ],
            ),
          ],
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        appBar: AppBar(title: const Text('Hata')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Sayfa bulunamadı',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(state.uri.toString()),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go('/dashboard'),
                child: const Text('Ana Sayfaya Dön'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
