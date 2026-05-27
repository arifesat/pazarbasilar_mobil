import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/customer_provider.dart';
import 'providers/batch_provider.dart';
import 'providers/production_provider.dart';
import 'providers/payment_provider.dart';
import 'data/services/api_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // intl 0.20+ requires per-locale data to be loaded before NumberFormat /
  // DateFormat constructors are called with a non-default locale. The
  // currency formatter "NumberFormat.currency(locale: 'tr_TR', symbol: '₺')"
  // throws on first build otherwise.
  await initializeDateFormatting('tr_TR');
  runApp(const PazarbasilarApp());
}

class PazarbasilarApp extends StatelessWidget {
  const PazarbasilarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiService>(
          create: (_) => ApiService(),
        ),
        ChangeNotifierProxyProvider<ApiService, AuthProvider>(
          create: (context) => AuthProvider(context.read<ApiService>()),
          update: (context, api, previous) => previous ?? AuthProvider(api),
        ),
        ChangeNotifierProxyProvider<ApiService, CustomerProvider>(
          create: (context) => CustomerProvider(context.read<ApiService>()),
          update: (context, api, previous) => previous ?? CustomerProvider(api),
        ),
        ChangeNotifierProxyProvider<ApiService, BatchProvider>(
          create: (context) => BatchProvider(context.read<ApiService>()),
          update: (context, api, previous) => previous ?? BatchProvider(api),
        ),
        ChangeNotifierProxyProvider<ApiService, ProductionProvider>(
          create: (context) => ProductionProvider(context.read<ApiService>()),
          update: (context, api, previous) => previous ?? ProductionProvider(api),
        ),
        ChangeNotifierProxyProvider<ApiService, PaymentProvider>(
          create: (context) => PaymentProvider(context.read<ApiService>()),
          update: (context, api, previous) => previous ?? PaymentProvider(api),
        ),
      ],
      child: const App(),
    );
  }
}
