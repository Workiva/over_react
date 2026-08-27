import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer_plugin/utilities/assist/assist.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:over_react_analyzer_plugin/src/component_usage.dart';
import 'package:over_react_analyzer_plugin/src/fluent_interface_util.dart';

class AddPropsAssist extends ResolvedCorrectionProducer {
  static const _assistKind = AssistKind('addProps', 31, 'Add props');

  AddPropsAssist({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  AssistKind get assistKind => _assistKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final usage = identifyUsage(node);
    if (usage == null || usage.cascadeExpression != null) return;

    final functionToWrap = usage.node.function;
    if (selectionOffset < functionToWrap.offset || selectionOffset + selectionLength > usage.node.end) return;

    await builder.addDartFileEdit(file, (editBuilder) {
      addProp(usage, editBuilder, unitResult.content, unitResult.lineInfo, buildNameEdit: (editBuilder) {
        editBuilder.selectHere();
      });
    });
  }
}
