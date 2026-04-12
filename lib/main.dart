import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/customer_provider.dart';
import 'providers/batch_provider.dart';
import 'providers/production_provider.dart';
import 'providers/payment_provider.dart';
import 'data/services/api_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
