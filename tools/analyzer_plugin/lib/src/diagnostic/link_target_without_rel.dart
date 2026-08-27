import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/error/error.dart';
import 'package:over_react_analyzer_plugin/src/component_usage.dart';
import 'package:over_react_analyzer_plugin/src/rules/component_usage_rule.dart';
import 'package:over_react_analyzer_plugin/src/util/ast_util.dart';

class LinkTargetUsageWithoutRelRule extends ComponentUsageRule {
  LinkTargetUsageWithoutRelRule()
      : super(
          name: 'over_react_avoid_link_target_vulnerability',
          description: r'Avoid setting a link target without rel="noopener noreferrer".',
        );

  static const code = LintCode(
    'over_react_avoid_link_target_vulnerability',
    "A target is set for links opening '{0}', which is a potential security vulnerability.",
    severity: DiagnosticSeverity.WARNING,
    correctionMessage: 'Always add rel="noopener noreferrer" when using a target for a link.',
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void checkComponentUsage(RuleContext context, FluentComponentUsage usage, InvocationExpression node) {
    String? hrefValue;
    (Expression, Expression)? targetPropSection;
    (Expression, Expression)? relPropSection;
    for (final prop in usage.cascadedProps) {
      final propName = prop.name.name;
      if (propName == 'href') {
        hrefValue = (prop.rightHandSide.staticType?.isDartCoreNull ?? false) ? null : prop.rightHandSide.toString();
      } else if (propName == 'target') {
        targetPropSection = (prop.leftHandSide, prop.rightHandSide);
      } else if (propName == 'rel') {
        relPropSection = (prop.leftHandSide, prop.rightHandSide);
      }
    }

    if (hrefValue == null ||
        targetPropSection == null ||
        (targetPropSection.$2.staticType?.isDartCoreNull ?? false)) {
      return;
    }

    const requiredRelValues = {
      'noopener',
      'noreferrer',
    };
    var actualRelValues = <String>{};
    if (relPropSection != null && (relPropSection.$2.staticType?.isDartCoreString ?? false)) {
      final declaredValues = getConstOrLiteralStringValueFrom(relPropSection.$2)?.split(' ').toSet();
      if (declaredValues != null) {
        actualRelValues = declaredValues;
      }
    }
    final missingRequiredRelValues = requiredRelValues.difference(actualRelValues);

    if (missingRequiredRelValues.isNotEmpty) {
      reportAtOffset(
        targetPropSection.$1.offset,
        targetPropSection.$2.end - targetPropSection.$1.offset,
        arguments: [hrefValue],
      );
    }
  }
}
