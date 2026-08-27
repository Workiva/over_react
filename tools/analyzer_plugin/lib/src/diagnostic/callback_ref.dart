import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart';
import 'package:over_react_analyzer_plugin/src/component_usage.dart';
import 'package:over_react_analyzer_plugin/src/rules/component_usage_rule.dart';

class CallbackRefRule extends ComponentUsageRule {
  CallbackRefRule()
      : super(
          name: 'over_react_prefer_use_or_create_ref',
          description: r'Avoid using callback refs to assign ref field values.',
        );

  static const code = LintCode(
    'over_react_prefer_use_or_create_ref',
    r'Avoid using callback refs to assign ref field values.',
    severity: DiagnosticSeverity.INFO,
    correctionMessage: 'Use the return value of useRef() / createRef() as the ref field value instead.',
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void checkComponentUsage(RuleContext context, FluentComponentUsage usage, InvocationExpression node) {
    for (final prop in usage.cascadedProps) {
      if (prop.name.name == 'ref') {
        final rhsStaticType = prop.rightHandSide.staticType;
        if (rhsStaticType != null &&
            context.typeSystem.isSubtypeOf(rhsStaticType, context.typeProvider.functionType)) {
          reportAtNode(prop.rightHandSide);
        }
      }
    }
  }
}
