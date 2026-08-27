import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart';
import 'package:over_react_analyzer_plugin/src/component_usage.dart';
import 'package:over_react_analyzer_plugin/src/rules/component_usage_rule.dart';
import 'package:over_react_analyzer_plugin/src/util/function_components.dart';

class ForwardOnlyDomPropsToDomBuildersRule extends ComponentUsageRule {
  ForwardOnlyDomPropsToDomBuildersRule()
      : super(
          name: 'over_react_forward_only_dom_props_to_dom_builders',
          description: r'Avoid forwarding custom props to a Dom builder.',
        );

  static const code = LintCode(
    'over_react_forward_only_dom_props_to_dom_builders',
    'Forwarding all props to a DOM component can result in unsupported prop warnings at runtime.',
    severity: DiagnosticSeverity.WARNING,
    correctionMessage: 'Use addUnconsumedDomProps instead of addUnconsumedProps.',
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void checkComponentUsage(RuleContext context, FluentComponentUsage usage, InvocationExpression node) {
    if (!usage.isDom) return;

    for (final invocation in usage.cascadedMethodInvocations) {
      final isFnComponent = getClosestFunctionComponent(usage.node) != null;
      final invocationName = invocation.methodName.name;
      if (!isFnComponent && invocationName != 'modifyProps') continue;

      final propModifier = isFnComponent
          ? invocation.node.methodName
          : invocation.node.argumentList.arguments.whereType<SimpleIdentifier>().firstOrNull;
      if (propModifier == null) continue;

      if (propModifier.name == 'addUnconsumedProps') {
        reportAtOffset(propModifier.offset, propModifier.length);
      }
    }
  }
}
