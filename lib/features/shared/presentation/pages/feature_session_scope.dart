import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/feature_session_controller.dart';

class FeatureSessionScope extends StatefulWidget {
  const FeatureSessionScope({super.key, required this.child, this.transport});
  final Widget child;
  final FeatureSessionTransport? transport;
  @override
  State<FeatureSessionScope> createState() => _FeatureSessionScopeState();
}

class _FeatureSessionScopeState extends State<FeatureSessionScope>
    with WidgetsBindingObserver {
  late final controller = FeatureSessionController(
    widget.transport ?? SupabaseFeatureSession(Supabase.instance.client),
  );
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(controller.start());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(controller.resume());
    } else {
      unawaited(controller.pause());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
