import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart' show range;
import 'package:over_react_analyzer_plugin/src/diagnostic/style_value_diagnostic.dart';
import 'package:over_react_analyzer_plugin/src/util/ast_util.dart';

class StyleValuePropertyFix extends ResolvedCorrectionProducer {
  static const _fixKind = FixKind(
    'over_react.fix.camelCaseCssProperty',
    200,
    'Use camelCase property name',
  );

  StyleValuePropertyFix({required super.context});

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

    final propertyName = getConstOrLiteralStringValueFrom(targetNode);
    if (propertyName == null || !propertyName.contains('-')) return;

    final camelCaseName = _spinalToCamelCase(propertyName);

    await builder.addDartFileEdit(file, (builder) {
      builder.addSimpleReplacement(range.node(targetNode), _stringLiteral(camelCaseName));
    });
  }
}

String _spinalToCamelCase(String spinal) {
  final parts = spinal.split('-').toList();
  return parts[0] + parts.skip(1).map(capitalize).join('');
}

String _stringLiteral(String content) => "'$content'";
