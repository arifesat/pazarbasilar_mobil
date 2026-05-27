import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../../data/services/api_service.dart';

/// Standard four-state view for any async list/detail screen.
///
/// Usage:
/// ```dart
/// AsyncStateBuilder<List<CustomerDto>>(
///   isLoading: provider.isLoading,
///   error: provider.errorMessage,
///   data: provider.customers,
///   isEmpty: (list) => list.isEmpty,
///   onRetry: provider.refresh,
///   builder: (context, customers) => ListView(...),
/// )
/// ```
///
/// Keeps every screen consistent: spinner, "boş", "hata + tekrar dene" all
/// look the same. Error path shows the validation summary when the failure
/// carries a Map of field errors (FAZ 7 backend).
class AsyncStateBuilder<T> extends StatelessWidget {
  final bool isLoading;
  final String? error;
  final T? data;
  final bool Function(T data)? isEmpty;
  final VoidCallback? onRetry;
  final Widget Function(BuildContext context, T data) builder;

  /// Optional override for the empty-state UI.
  final Widget? emptyWidget;

  /// Optional override for the loading-state UI.
  final Widget? loadingWidget;

  const AsyncStateBuilder({
    super.key,
    required this.isLoading,
    required this.error,
    required this.data,
    required this.builder,
    this.isEmpty,
    this.onRetry,
    this.emptyWidget,
    this.loadingWidget,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading && data == null) {
      return loadingWidget ?? const _DefaultLoading();
    }

    if (error != null) {
      return _ErrorState(message: error!, onRetry: onRetry);
    }

    if (data == null) {
      return emptyWidget ?? const _DefaultEmpty();
    }

    if (isEmpty != null && isEmpty!(data as T)) {
      return emptyWidget ?? const _DefaultEmpty();
    }

    return builder(context, data as T);
  }
}

class _DefaultLoading extends StatelessWidget {
  const _DefaultLoading();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SpinKitFadingCircle(
            color: Theme.of(context).colorScheme.primary,
            size: 48,
          ),
          const SizedBox(height: 16),
          Text(
            'Yükleniyor...',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _DefaultEmpty extends StatelessWidget {
  const _DefaultEmpty();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 64,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            'Gösterilecek kayıt yok',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const _ErrorState({required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Bir hata oluştu',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Tekrar Dene'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Tiny helper to surface ApiException details consistently in snackbars.
/// Validation errors get inlined under the main message.
extension ApiExceptionSnackBar on BuildContext {
  void showApiError(Object error) {
    final theme = Theme.of(this);
    String text;
    if (error is ApiException) {
      text = error.hasValidationErrors
          ? '${error.message}\n${error.validationSummary}'
          : error.message;
    } else {
      text = error.toString();
    }
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: theme.colorScheme.error,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }
}
