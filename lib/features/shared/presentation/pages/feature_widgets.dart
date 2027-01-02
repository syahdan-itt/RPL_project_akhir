import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/core/theme/app_theme.dart';

import 'feature_access_guard.dart';

const featureGreen = AppTheme.primary;
const featurePale = AppTheme.successSurface;

class FeaturePage extends StatelessWidget {
  const FeaturePage({
    super.key,
    required this.title,
    required this.child,
    this.actions,
  });
  final String title;
  final Widget child;
  final List<Widget>? actions;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.background,
    appBar: AppBar(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      actions: actions,
      backgroundColor: AppTheme.background,
      surfaceTintColor: Colors.transparent,
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: child,
        ),
      ),
    ),
  );
}

class FeatureCard extends StatelessWidget {
  const FeatureCard({super.key, required this.child, this.highlight = false});
  final Widget child;
  final bool highlight;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: highlight ? featurePale : AppTheme.surface,
      border: Border.all(color: AppTheme.border),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Material(type: MaterialType.transparency, child: child),
  );
}

class RemoteContent<T> extends StatefulWidget {
  const RemoteContent({
    super.key,
    required this.load,
    required this.builder,
    this.listenForChanges = true,
  });
  final Future<T> Function() load;
  final Widget Function(T, Future<void> Function()) builder;
  final bool listenForChanges;
  @override
  State<RemoteContent<T>> createState() => _RemoteContentState<T>();
}

class _RemoteContentState<T> extends State<RemoteContent<T>> {
  T? data;
  bool loading = true;
  bool failed = false;
  int generation = 0;
  @override
  void initState() {
    super.initState();
    if (widget.listenForChanges) {
      FeatureAccess.refresh.addListener(invalidate);
    }
    reload();
  }

  void invalidate() {
    reload();
  }

  @override
  void dispose() {
    if (widget.listenForChanges) {
      FeatureAccess.refresh.removeListener(invalidate);
    }
    generation++;
    data = null;
    super.dispose();
  }

  Future<void> reload() async {
    final current = ++generation;
    setState(() {
      loading = true;
      failed = false;
      data = null;
    });
    if (!FeatureAccess.ready.value ||
        FeatureAccess.status.value != PrivacyStatus.active) {
      return;
    }
    try {
      final result = await widget.load();
      if (mounted && current == generation) {
        setState(() {
          data = result;
          loading = false;
        });
      }
    } catch (_) {
      if (mounted && current == generation) {
        setState(() {
          failed = true;
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (failed || data == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 40),
              const SizedBox(height: 12),
              const Text(
                'Data tidak tersedia. Periksa koneksi dan hak akses Anda.',
                textAlign: TextAlign.center,
              ),
              TextButton(onPressed: reload, child: const Text('Coba lagi')),
            ],
          ),
        ),
      );
    }
    return widget.builder(data as T, reload);
  }
}

InputDecoration featureInput(String? label) {
  OutlineInputBorder outline(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );
  return InputDecoration(
    labelText: label,
    filled: true,
    fillColor: AppTheme.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: outline(AppTheme.border),
    enabledBorder: outline(AppTheme.border),
    focusedBorder: outline(AppTheme.primary),
    errorBorder: outline(AppTheme.error),
    focusedErrorBorder: outline(AppTheme.error),
  );
}

Future<bool> confirmFeature(
  BuildContext context,
  String title,
  String message, {
  String confirmLabel = 'Konfirmasi',
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(message)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    ) ??
    false;

class FeatureMessage extends StatelessWidget {
  const FeatureMessage(this.message, {super.key, this.error = false});
  final String message;
  final bool error;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(
      message,
      style: TextStyle(color: error ? AppTheme.error : featureGreen),
    ),
  );
}
