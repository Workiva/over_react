import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart' show range;
import 'package:over_react_analyzer_plugin/src/util/ast_util.dart';

class StyleValueFix extends ResolvedCorrectionProducer {
  static const _fixKind = FixKind(
    'over_react.fix.convertStringCssValueToNumber',
    200,
    "Convert to number (and treat as 'px')",
  );

  StyleValueFix({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => _fixKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final coveringNode = this.coveringNode;
    if (coveringNode is! Expression) return;
    final Expression targetNode = coveringNode;

    final stringValue = getConstOrLiteralStringValueFrom(targetNode);
    if (stringValue == null) return;

    final numValue = num.tryParse(stringValue);
    if (numValue == null) return;

    final replacement = numValue == numValue.toInt()
        ? numValue.toInt().toString()
        : numValue.toString();

    await builder.addDartFileEdit(file, (builder) {
      builder.addSimpleReplacement(range.node(targetNode), replacement);
    });
  }
}
