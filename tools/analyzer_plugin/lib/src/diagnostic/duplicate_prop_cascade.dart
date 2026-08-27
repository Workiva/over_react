import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart';
import 'package:collection/collection.dart';
import 'package:over_react_analyzer_plugin/src/component_usage.dart';
import 'package:over_react_analyzer_plugin/src/rules/component_usage_rule.dart';

class DuplicatePropCascadeRule extends ComponentUsageRule {
  DuplicatePropCascadeRule()
      : super(
          name: 'over_react_duplicate_prop_cascade',
          description: r'Avoid setting the same prop more than once on a component builder.',
        );

  static const code = LintCode(
    'over_react_duplicate_prop_cascade',
    "Prop '{0}' is set more than once ({1} of {2}). This is most likely a typo.",
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void checkComponentUsage(
    RuleContext context,
    FluentComponentUsage usage,
    InvocationExpression node,
  ) {
    final propUsagesByName = groupBy<PropAssignment, String>(usage.cascadedProps, (prop) {
      final prefix = prop.prefix;
      if (prefix != null && prefix.name != 'dom') {
        return '${prefix.name}.${prop.name.name}';
      }

      final enclosingElementName = prop.staticElement?.enclosingElement?.name ?? '';
      if (['DomPropsMixin', 'UbiquitousDomPropsMixin'].contains(enclosingElementName)) {
        return prop.name.name;
      }

      return '$enclosingElementName.${prop.name.name}';
    });
    final propUsagesWithDuplicates = propUsagesByName.values.where((usages) => usages.length > 1);
    for (final propUsages in propUsagesWithDuplicates) {
      for (var i = 0; i < propUsages.length; i++) {
        final propWithWarning = propUsages[i];
        reportAtNode(
          propWithWarning.leftHandSide,
          arguments: [propWithWarning.name.name, i + 1, propUsages.length],
        );
      }
    }
  }
}
