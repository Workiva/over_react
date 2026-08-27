import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_dart.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart' show range;
import 'package:over_react_analyzer_plugin/src/component_usage.dart';
import 'package:over_react_analyzer_plugin/src/fluent_interface_util.dart';
import 'package:over_react_analyzer_plugin/src/fluent_interface_util/cascade_edits.dart';
import 'package:over_react_analyzer_plugin/src/rules/component_usage_rule.dart';

class VariadicChildrenRule extends ComponentUsageRule {
  VariadicChildrenRule()
      : super(
          name: 'over_react_variadic_children',
          description: r'Prefer passing children as arguments instead of wrapping them in Iterables.',
        );

  static const code = LintCode(
    'over_react_variadic_children',
    'Prefer passing children as arguments instead of as a keyed list.',
    severity: DiagnosticSeverity.INFO,
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void checkComponentUsage(RuleContext context, FluentComponentUsage usage, InvocationExpression node) {
    final arguments = usage.node.argumentList.arguments;
    if (arguments.length == 1 && arguments.single is ListLiteral) {
      final list = arguments.single as ListLiteral;
      reportAtNode(list);
    }
  }
}

void convertUsageListLiteralToVariadicChildren(
  DartFileEditBuilder builder,
  ListLiteral listLiteral, {
  bool removeKeyFromChildren = true,
}) {
  builder.addDeletion(range.token(listLiteral.leftBracket));
  builder.addDeletion(range.token(listLiteral.rightBracket));

  if (!removeKeyFromChildren) return;

  final usagesInList = listLiteral.elements.whereType<InvocationExpression>().map(getComponentUsage).nonNulls;
  for (final usage in usagesInList) {
    for (final prop in usage.cascadedProps) {
      if (prop.name.name == 'key') {
        removeProp(usage, builder, prop);
      }
    }
  }
}
