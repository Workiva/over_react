import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:over_react_analyzer_plugin/src/component_usage.dart';
import 'package:over_react_analyzer_plugin/src/fluent_interface_util/cascade_edits.dart';

class MissingRequiredPropFix extends ResolvedCorrectionProducer {
  static const _fixKind = FixKind(
    'over_react.fix.addRequiredProp',
    200,
    "Add required prop",
  );

  MissingRequiredPropFix({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => _fixKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final invocation = node.thisOrAncestorOfType<InvocationExpression>();
    if (invocation == null) return;
    final usage = getComponentUsage(invocation);
    if (usage == null) return;

    final messageText = diagnostic?.problemMessage.messageText(includeUrl: false);
    if (messageText == null) return;

    final match = RegExp(r"'(\w+)' from '").firstMatch(messageText);
    if (match == null) return;
    final propName = match.group(1)!;

    await builder.addDartFileEdit(file, (builder) {
      addProp(
        usage,
        builder,
        unitResult.content,
        unitResult.lineInfo,
        name: propName,
        buildValueEdit: (builder) {
          builder.selectHere();
        },
      );
    });
  }
}
