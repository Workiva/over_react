import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart';
import 'package:over_react_analyzer_plugin/src/component_usage.dart';
import 'package:over_react_analyzer_plugin/src/rules/component_usage_rule.dart';
import 'package:over_react_analyzer_plugin/src/util/ast_util.dart';
import 'package:over_react_analyzer_plugin/src/util/util.dart';

class IteratorKeyRule extends ComponentUsageRule {
  IteratorKeyRule()
      : super(
          name: 'over_react_missing_key',
          description: r'Avoid placing elements within iterators without setting props.key to a unique value.',
        );

  static const code = LintCode(
    'over_react_missing_key',
    "Missing key for child in {0}.",
    severity: DiagnosticSeverity.WARNING,
    correctionMessage: "Try adding a unique 'key' prop to the child, "
        " or passing children as arguments as opposed to wrapping them in a list literal.",
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void checkComponentUsage(RuleContext context, FluentComponentUsage usage, InvocationExpression node) {
    final arguments = usage.node.argumentList.arguments;

    for (final argument in arguments) {
      if (argument is ListLiteral) {
        final componentUsagesInList =
            argument.elements.whereType<InvocationExpression>().map(getComponentUsage).nonNulls;

        for (final listUsage in componentUsagesInList) {
          if (!_doesElementHaveKeyProp(listUsage)) {
            reportAtNode(listUsage.node, arguments: ["list literal"]);
          }
        }
      } else if (argument is MethodInvocation) {
        MethodInvocation? mapStatement;
        final invokedMethods = _buildInvocationList(argument);
        for (final method in invokedMethods) {
          if (method.methodName.name == 'map') {
            mapStatement = method;
          }
        }
        if (mapStatement == null) continue;

        final mapStatementFuncArg = mapStatement.argumentList.arguments.firstOrNull?.tryCast<FunctionExpression>();
        if (mapStatementFuncArg == null) continue;

        final returnedComponentUsages = mapStatementFuncArg.body.returnExpressions
            .whereType<InvocationExpression>()
            .map(getComponentUsage)
            .nonNulls;
        for (final returnedUsage in returnedComponentUsages) {
          if (!_doesElementHaveKeyProp(returnedUsage)) {
            reportAtNode(returnedUsage.node, arguments: ["'Iterable.map'"]);
          }
        }
      }
    }
  }

  bool _doesElementHaveKeyProp(FluentComponentUsage element) =>
      element.cascadedProps.any((prop) => prop.name.name == 'key');

  List<MethodInvocation> _buildInvocationList(MethodInvocation method) {
    final methodsInvoked = <MethodInvocation>[];
    for (MethodInvocation? current = method; current != null; current = current.target.tryCast<MethodInvocation>()) {
      methodsInvoked.add(current);
    }
    return methodsInvoked;
  }
}
