import 'dart:async';

import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/dart/element/type_provider.dart';
import 'package:analyzer/dart/element/type_system.dart';
import 'package:analyzer/error/error.dart';
import 'package:over_react_analyzer_plugin/src/component_usage.dart';
import 'package:over_react_analyzer_plugin/src/rules/component_usage_rule.dart';
import 'package:over_react_analyzer_plugin/src/util/ast_util.dart';
import 'package:over_react_analyzer_plugin/src/util/constants.dart';
import 'package:over_react_analyzer_plugin/src/util/react_types.dart';
import 'package:over_react_analyzer_plugin/src/fluent_interface_util.dart';
import 'package:over_react_analyzer_plugin/src/util/util.dart';

class InvalidChildRule extends ComponentUsageRule {
  InvalidChildRule()
      : super(
          name: 'over_react_invalid_child',
          description: r'Do not use unsupported types as component children.',
        );

  static const code = LintCode(
    'over_react_invalid_child',
    "Objects of type '{0}' are not valid React children.",
    severity: DiagnosticSeverity.ERROR,
    correctionMessage: 'Try using one of the supported types: $supportedOverReactChildTypes.',
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void checkComponentUsage(RuleContext context, FluentComponentUsage usage, InvocationExpression node) {
    for (final argument in usage.node.argumentList.arguments) {
      final argumentExpr = argument.argumentExpression;
      _validateReactChildType(argumentExpr.staticType, context.typeSystem, context.typeProvider,
          onInvalidType: (invalidType) {
        if (couldBeMissingBuilderInvocation(argumentExpr)) {
          reportAtNode(
            argumentExpr,
            arguments: [invalidType.getDisplayString(), missingBuilderMessageSuffix],
          );
        } else if (invalidType is FunctionType || invalidType.isDartCoreFunction) {
          // Functions can be used as children
        } else {
          reportAtNode(argumentExpr, arguments: [invalidType.getDisplayString()]);
        }
      });
    }
  }
}

void _validateReactChildType(DartType? type, TypeSystem typeSystem, TypeProvider typeProvider,
    {required void Function(DartType invalidType) onInvalidType}) {
  if (type == null) return;
  if (type.isDartCoreNull) return;
  final nonNullType = typeSystem.promoteToNonNull(type);
  if (nonNullType is DynamicType || nonNullType.isDartCoreObject) return;
  if (nonNullType.isReactElement) return;
  if (nonNullType.isDartCoreString) return;
  if (typeSystem.isSubtypeOf(nonNullType, typeProvider.numType)) return;
  if (nonNullType.isDartCoreBool) return;
  if (typeSystem.isSubtypeOf(nonNullType, typeProvider.iterableDynamicType)) {
    final iterableTypeArg = type.typeOrBound.asInstanceOf(typeProvider.iterableElement)?.typeArguments.firstOrNull;
    if (iterableTypeArg != null) {
      _validateReactChildType(iterableTypeArg, typeSystem, typeProvider, onInvalidType: onInvalidType);
    }
    return;
  }

  onInvalidType(nonNullType);
}

Future<void> validateReactChildType(DartType? type, TypeSystem typeSystem, TypeProvider typeProvider,
    {required FutureOr<void> Function(DartType invalidType) onInvalidType}) async {
  if (type == null) return;
  if (type.isDartCoreNull) return;
  final nonNullType = typeSystem.promoteToNonNull(type);
  if (nonNullType is DynamicType || nonNullType.isDartCoreObject) return;
  if (nonNullType.isReactElement) return;
  if (nonNullType.isDartCoreString) return;
  if (typeSystem.isSubtypeOf(nonNullType, typeProvider.numType)) return;
  if (nonNullType.isDartCoreBool) return;
  if (typeSystem.isSubtypeOf(nonNullType, typeProvider.iterableDynamicType)) {
    final iterableTypeArg = type.typeOrBound.asInstanceOf(typeProvider.iterableElement)?.typeArguments.firstOrNull;
    if (iterableTypeArg != null) {
      await validateReactChildType(iterableTypeArg, typeSystem, typeProvider, onInvalidType: onInvalidType);
    }
    return;
  }

  await onInvalidType(nonNullType);
}
