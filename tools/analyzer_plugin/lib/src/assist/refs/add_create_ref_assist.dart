import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer_plugin/utilities/assist/assist.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:over_react_analyzer_plugin/src/component_usage.dart';

import 'add_create_ref.dart' as ref_util;

class AddUseOrCreateRefAssist extends ResolvedCorrectionProducer {
  static const _assistKind = AssistKind('addRef', 32, 'Add ref');

  AddUseOrCreateRefAssist({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  AssistKind get assistKind => _assistKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final usage = identifyUsage(node);
    if (usage == null) return;

    if (usage.cascadedProps.any((prop) => prop.name.name == 'ref')) return;

    await builder.addDartFileEdit(file, (editBuilder) {
      ref_util.addUseOrCreateRef(editBuilder, usage, unitResult);
    });
  }
}
