import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';
import 'package:over_react_analyzer_plugin/src/component_usage.dart';
import 'package:over_react_analyzer_plugin/src/rules/component_usage_rule.dart';
import 'package:over_react_analyzer_plugin/src/util/ast_util.dart';
import 'package:over_react_analyzer_plugin/src/util/util.dart';

class BadKeyRule extends MultiComponentUsageRule {
  BadKeyRule()
      : super(
          name: 'over_react_bad_key',
          description: r'Avoid deriving React keys from values that are not unique.',
        );

  static const hashCodeCode = LintCode(
    'over_react_hash_code_as_key',
    "Keys shouldn't be derived from hashCode since it is not unique."
        " While 'hashCode' may seem like it is 'unique enough', 'hashCode' values by design"
        " can collide with each other, and may collide often based on how they're implemented.",
    severity: DiagnosticSeverity.WARNING,
    correctionMessage:
        r'Try using other information, such as a unique ID field on the object or an index, to construct the key instead.',
  );

  static const toStringCode = LintCode(
    'over_react_object_to_string_as_key',
    "Keys shouldn't be derived from '{0}.toString()'{1} since the value is the same for all instances.",
    severity: DiagnosticSeverity.WARNING,
    correctionMessage:
        r'Try using other information, such as a unique ID field on the object or an index, to construct the key instead.',
  );

  static const dynamicOrObjectCode = LintCode(
    'over_react_unknown_key_type',
    "Keys derived from '{0}.toString()'{1} may not be unique.",
    severity: DiagnosticSeverity.WARNING,
    correctionMessage: "Try using more specific typing, or using other information to construct the key.",
  );

  static const lowQualityCode = LintCode(
    'over_react_low_quality_key',
    "Keys shouldn't be derived from '{0}.toString()'{1} since they have a high chance of colliding.",
    severity: DiagnosticSeverity.WARNING,
    correctionMessage:
        r'Try using other information, such as a unique ID field on the object or an index, to construct the key instead.',
  );

  @override
  List<LintCode> get diagnosticCodes => [hashCodeCode, toStringCode, dynamicOrObjectCode, lowQualityCode];

  @override
  void checkComponentUsage(RuleContext context, FluentComponentUsage usage, InvocationExpression node) {
    for (final prop in usage.cascadedProps) {
      if (prop.name.name != 'key') continue;

      if (prop.rightHandSide.toSource().contains('.hashCode')) {
        reportAtNode(prop.rightHandSide, diagnosticCode: hashCodeCode);
      }

      _processToStringedExpressionInKey(context, prop.rightHandSide);

      final visitor = _ToStringedVisitor();
      prop.rightHandSide.accept(visitor);
      for (final expression in visitor.toStringedExpressions) {
        _processToStringedExpressionInKey(context, expression);
      }
    }
  }

  void _processToStringedExpressionInKey(RuleContext context, Expression expression) {
    if (expression.isEmptyIdentifier) return;

    final topLevelKeyType = expression.staticType;
    if (topLevelKeyType == null) return;
    if (topLevelKeyType is InvalidType) return;

    final typedProvider = context.typeProvider;

    final isIterableOrMap =
        topLevelKeyType is! DynamicType &&
        !topLevelKeyType.isDartCoreNull &&
            [
              typedProvider.iterableType(typedProvider.dynamicType),
              typedProvider.mapType(typedProvider.dynamicType, typedProvider.dynamicType),
            ].any((type) => context.typeSystem.isSubtypeOf(topLevelKeyType, type));

    final keyTypesToProcess =
        isIterableOrMap && topLevelKeyType is InterfaceType ? topLevelKeyType.typeArguments : [topLevelKeyType];

    for (final type in keyTypesToProcess) {
      getTypeContextString() =>
          type == topLevelKeyType ? '' : ' (from ${topLevelKeyType.getDisplayString()})';

      if (type.isDartCoreNum ||
          type.isDartCoreInt ||
          type.isDartCoreDouble ||
          type.isDartCoreString ||
          type.isDartCoreSymbol) {
        // Ignore core types that have good toString implementations.
      } else if (type.isDartCoreObject || type is DynamicType) {
        reportAtNode(
          expression,
          diagnosticCode: dynamicOrObjectCode,
          arguments: [type.getDisplayString(), getTypeContextString()],
        );
      } else if (type.isDartCoreBool || type.isDartCoreNull) {
        reportAtNode(
          expression,
          diagnosticCode: lowQualityCode,
          arguments: [type.getDisplayString(), getTypeContextString()],
        );
      } else if (type.element != null && _inheritsToStringImplFromObject(type.element!)) {
        reportAtNode(
          expression,
          diagnosticCode: toStringCode,
          arguments: [type.getDisplayString(), getTypeContextString()],
        );
      }
    }
  }

  static bool _inheritsToStringImplFromObject(Element element) =>
      element is! EnumElement &&
      (element
          .tryCast<InterfaceElement>()
          ?.lookUpConcreteMethod('toString', element.library!)
          ?.thisOrAncestorOfType<InterfaceElement>()
          ?.thisType
          .isDartCoreObject ??
      false);
}

class _ToStringedVisitor extends RecursiveAstVisitor<void> {
  final toStringedExpressions = <Expression>[];

  @override
  void visitMethodInvocation(MethodInvocation node) {
    super.visitMethodInvocation(node);

    if (node.methodName.name == 'toString') {
      final target = node.realTarget;
      if (target != null) {
        toStringedExpressions.add(target);
      }
    }
  }

  @override
  void visitInterpolationExpression(InterpolationExpression node) {
    super.visitInterpolationExpression(node);

    final expression = node.expression;
    if (!(expression is MethodInvocation && expression.methodName.name != 'toString')) {
      toStringedExpressions.add(expression);
    }
  }
}
