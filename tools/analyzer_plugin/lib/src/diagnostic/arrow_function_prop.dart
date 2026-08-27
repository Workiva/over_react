import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart';
import 'package:over_react_analyzer_plugin/src/component_usage.dart';
import 'package:over_react_analyzer_plugin/src/rules/component_usage_rule.dart';

class ArrowFunctionPropCascadeRule extends ComponentUsageRule {
  ArrowFunctionPropCascadeRule()
      : super(
          name: 'over_react_cascaded_arrow_functions',
          description: r"Props can't be cascaded after unparenthesized arrow functions.",
        );

  static const code = LintCode(
    'over_react_cascaded_arrow_functions',
    "Props can't be cascaded after unparenthesized arrow functions.",
    severity: DiagnosticSeverity.ERROR,
    correctionMessage: 'Try wrapping the arrow functions in parentheses or using a block function.',
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void checkComponentUsage(RuleContext context, FluentComponentUsage usage, InvocationExpression node) {
    for (final prop in usage.cascadedProps) {
      final rhs = prop.rightHandSide;
      if (rhs is FunctionExpression && rhs.body is ExpressionFunctionBody) {
        final body = rhs.body as ExpressionFunctionBody;

        if (body.expression is! CascadeExpression) continue;

        var wrapOffset = rhs.offset;
        var wrapEnd = rhs.end;

        final expression = body.expression;
        if (expression is CascadeExpression) {
          wrapEnd = expression.target.end;
        }

        reportAtOffset(wrapOffset, wrapEnd - wrapOffset);
      }
    }
  }
}
