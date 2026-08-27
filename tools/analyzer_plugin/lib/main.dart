import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';

final plugin = OverReactPlugin();

class OverReactPlugin extends Plugin {
  @override
  String get name => 'over_react';

  @override
  void register(PluginRegistry registry) {
    // Rules, fixes, and assists will be registered here incrementally
    // as diagnostics are migrated from the legacy plugin system.
  }
}
