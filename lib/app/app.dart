import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/constants/device_specs.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class JioRemoteProApp extends StatefulWidget {
  final String initialLocation;

  const JioRemoteProApp({super.key, this.initialLocation = '/'});

  @override
  State<JioRemoteProApp> createState() => _JioRemoteProAppState();
}

class _JioRemoteProAppState extends State<JioRemoteProApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createAppRouter(initialLocation: widget.initialLocation);
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp.router(
        title: DeviceSpecs.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme(),
        routerConfig: _router,
      ),
    );
  }
}
