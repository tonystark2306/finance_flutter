// A tiny useQuery-like helper: runs [load] and rebuilds when [loadKey] changes
// (callers key it on AppState.dataVersion + local filters).
import 'package:flutter/material.dart';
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
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text('Error: ${snap.error}',
                  style: const TextStyle(color: Colors.red)),
            ),
          );
        }
        return widget.builder(context, snap.data as T);
      },
    );
  }
}
