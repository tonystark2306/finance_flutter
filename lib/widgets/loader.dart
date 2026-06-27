// A tiny useQuery-like helper: runs [load] and rebuilds when [loadKey] changes
// (callers key it on AppState.dataVersion + local filters).
import 'package:flutter/material.dart';
import '../api_client.dart';
import '../theme.dart';
import 'ui.dart';

class Loader<T> extends StatefulWidget {
  final Object loadKey;
  final Future<T> Function() load;
  final Widget Function(BuildContext, T) builder;
  final Widget? loading;
  const Loader({
    super.key,
    required this.loadKey,
    required this.load,
    required this.builder,
    this.loading,
  });

  @override
  State<Loader<T>> createState() => _LoaderState<T>();
}

class _LoaderState<T> extends State<Loader<T>> {
  late Future<T> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.load();
  }

  @override
  void didUpdateWidget(Loader<T> old) {
    super.didUpdateWidget(old);
    if (old.loadKey != widget.loadKey) {
      _future = widget.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return widget.loading ?? const Skeleton(height: 48);
        }
        if (snap.hasError) {
          return _ErrorRetry(
            error: snap.error,
            onRetry: () => setState(() => _future = widget.load()),
          );
        }
        return widget.builder(context, snap.data as T);
      },
    );
  }
}

class _ErrorRetry extends StatelessWidget {
  final Object? error;
  final VoidCallback onRetry;
  const _ErrorRetry({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isNetwork = error is! ApiError; // Dio/connection failures
    final msg = error is ApiError
        ? (error as ApiError).message
        : 'Không kết nối được máy chủ.';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isNetwork ? Icons.wifi_off_rounded : Icons.error_outline,
              size: 30, color: p.mutedForeground),
          const SizedBox(height: 10),
          Text(msg,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: p.mutedForeground)),
          const SizedBox(height: 12),
          AppButton(
            variant: BtnVariant.outline,
            onPressed: onRetry,
            child: const BtnContent('Thử lại', icon: Icons.refresh),
          ),
        ],
      ),
    );
  }
}
