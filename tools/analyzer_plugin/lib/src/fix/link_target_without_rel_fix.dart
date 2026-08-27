import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:over_react_analyzer_plugin/src/component_usage.dart';
import 'package:over_react_analyzer_plugin/src/fluent_interface_util/cascade_edits.dart';
import 'package:over_react_analyzer_plugin/src/util/ast_util.dart';

class LinkTargetWithoutRelFix extends ResolvedCorrectionProducer {
  static const _fixKind = FixKind(
    'over_react.fix.addRelNoopenerNoreferrer',
    200,
    'Add rel="noopener noreferrer"',
  );

  LinkTargetWithoutRelFix({required super.context});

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

    (Expression, Expression)? relPropSection;
    for (final prop in usage.cascadedProps) {
      if (prop.name.name == 'rel') {
        relPropSection = (prop.leftHandSide, prop.rightHandSide);
      }
    }

    const requiredRelValues = {'noopener', 'noreferrer'};
    var actualRelValues = <String>{};
    var offerQuickFix = relPropSection == null || (relPropSection.$2.staticType?.isDartCoreNull ?? false);

    if (relPropSection != null && (relPropSection.$2.staticType?.isDartCoreString ?? false)) {
      final declaredValues = getConstOrLiteralStringValueFrom(relPropSection.$2)?.split(' ').toSet();
      if (declaredValues != null) {
        actualRelValues = declaredValues;
      }
    }

    final missingRequiredRelValues = requiredRelValues.difference(actualRelValues);
    if (missingRequiredRelValues.isEmpty) return;

    if (!offerQuickFix) return;

    await builder.addDartFileEdit(file, (builder) {
      if (relPropSection == null) {
        addProp(usage, builder, unitResult.content, unitResult.lineInfo,
            name: 'rel', value: "'noopener noreferrer'");
      } else {
        builder.addSimpleReplacement(
          SourceRange(relPropSection.$2.offset, relPropSection.$2.length),
          "'noopener noreferrer'",
        );
      }
    });
  }
}
