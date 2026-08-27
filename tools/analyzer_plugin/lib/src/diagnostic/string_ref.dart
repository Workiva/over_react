import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart';
import 'package:over_react_analyzer_plugin/src/component_usage.dart';
import 'package:over_react_analyzer_plugin/src/rules/component_usage_rule.dart';

class StringRefRule extends ComponentUsageRule {
  StringRefRule()
      : super(
          name: 'over_react_string_ref',
          description: r'Avoid using deprecated string refs.',
        );

  static const code = LintCode(
    'over_react_string_ref',
    'String refs are deprecated.',
    severity: DiagnosticSeverity.INFO,
    correctionMessage: 'Try using createRef() or a callback ref instead.',
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void checkComponentUsage(RuleContext context, FluentComponentUsage usage, InvocationExpression node) {
    for (final prop in usage.cascadedProps) {
      if (prop.name.name == 'ref' && (prop.rightHandSide.staticType?.isDartCoreString ?? false)) {
        reportAtNode(prop.rightHandSide);
      }
    }
  }
}
