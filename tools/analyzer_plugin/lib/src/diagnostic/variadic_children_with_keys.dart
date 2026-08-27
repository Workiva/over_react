import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart';
import 'package:over_react_analyzer_plugin/src/component_usage.dart';
import 'package:over_react_analyzer_plugin/src/rules/component_usage_rule.dart';
import 'package:over_react_analyzer_plugin/src/util/ast_util.dart';

class VariadicChildrenWithKeysRule extends ComponentUsageRule {
  VariadicChildrenWithKeysRule()
      : super(
          name: 'over_react_unnecessary_key',
          description: r'Avoid using keys when not necessary.',
        );

  static const code = LintCode(
    'over_react_unnecessary_key',
    "Keying this child is not necessary because {0}.",
    severity: DiagnosticSeverity.INFO,
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void checkComponentUsage(RuleContext context, FluentComponentUsage usage, InvocationExpression node) {
    String? reasonWhyUnnecessary;
    final parentMethodName = usage.node.thisOrAncestorOfType<MethodDeclaration>()?.name.lexeme;

    final parent = usage.node.parent;

    if (parent is ArgumentList) {
      final enclosingUsage = identifyUsage(parent.parent);

      if (enclosingUsage?.node.argumentList == parent) {
        reasonWhyUnnecessary = "it's passed as an argument as opposed to inside an Iterable";
      }
    } else if (parent is ReturnStatement && parentMethodName == 'render') {
      reasonWhyUnnecessary = "it's returned directly from 'render'";
    }

    if (reasonWhyUnnecessary != null) {
      for (final prop in usage.cascadedProps) {
        if (prop.name.name == 'key' && isAConstantValue(prop.rightHandSide)) {
          reportAtNode(
            prop.node,
            arguments: [reasonWhyUnnecessary],
          );
        }
      }
    }
  }
}
