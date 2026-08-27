import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';
import 'package:over_react_analyzer_plugin/src/component_usage.dart';
import 'package:over_react_analyzer_plugin/src/rules/component_usage_rule.dart';
import 'package:over_react_analyzer_plugin/src/util/ast_util.dart';
import 'package:over_react_analyzer_plugin/src/util/prop_declarations/props_set_by_factory.dart';
import 'package:over_react_analyzer_plugin/src/util/prop_forwarding/forwarded_props.dart';
import 'package:over_react_analyzer_plugin/src/util/weak_map.dart';

import '../util/prop_declarations/required_props.dart';

class MissingRequiredPropRule extends MultiComponentUsageRule {
  MissingRequiredPropRule()
      : super(
          name: 'over_react_missing_required_prop',
          description: r'Always provide required props.',
        );

  static const lateRequiredCode = LintCode(
    'over_react_late_required_prop',
    "Missing required late prop {0}.",
    severity: DiagnosticSeverity.WARNING,
    correctionMessage:
        "Either set this prop, or mix it into the enclosing component's props and forward it."
        " Or, if this is a wrapper component that sets this prop within its render,"
        " disable validation for this prop (see instructions in documentation link).",
  );

  static const annotationRequiredCode = LintCode(
    'over_react_annotation_required_prop',
    "Missing @requiredProp {0}.",
    severity: DiagnosticSeverity.INFO,
    correctionMessage:
        "Either set this prop, or mix it into the enclosing component's props and forward it."
        " Or, if this is a wrapper component that sets this prop within its render,"
        " disable validation for this prop (see instructions in documentation link).",
  );

  static LintCode _codeForRequiredness(PropRequiredness requiredness) {
    switch (requiredness) {
      case PropRequiredness.late:
        return lateRequiredCode;
      case PropRequiredness.annotation:
        return annotationRequiredCode;
      case PropRequiredness.ignoredViaDefault:
      case PropRequiredness.ignoredByConsumingClass:
      case PropRequiredness.none:
        throw ArgumentError('Only values considered required can be passed; got PropRequiredness.none', 'requiredness');
    }
  }

  @override
  List<LintCode> get diagnosticCodes => [lateRequiredCode, annotationRequiredCode];

  static final _cachedGetAllRequiredProps = memoizeWithWeakMap(getAllRequiredProps);
  static final _cachedGetPropsSetByFactory = memoizeWithWeakMap(getPropsSetByFactory);

  @override
  void checkComponentUsage(RuleContext context, FluentComponentUsage usage, InvocationExpression node) {
    if (usage.factory == null) return;

    var builderType = usage.builder.staticType;
    if (builderType == null) return;

    final propsClassElement = builderType.typeOrBound.element;
    if (propsClassElement is! InterfaceElement) return;

    if (const {'DomProps', 'SvgProps'}.contains(propsClassElement.name)) return;

    final validationDisabledForUsage = usage.cascadedMethodInvocations
        .any((invocation) => invocation.methodName.name == 'disableRequiredPropValidation');
    if (validationDisabledForUsage) return;

    final requiredPropInfo = _cachedGetAllRequiredProps(propsClassElement);

    late final propsSetByFactory = () {
      final factory = usage.factory;
      if (factory == null) return null;

      final factoryElement = getFactoryElement(factory);
      if (factoryElement == null) return null;

      return _cachedGetPropsSetByFactory(factoryElement);
    }();
    late final forwardedProps = computeForwardedProps(usage);
    late final presentPropNames =
        usage.cascadedProps.where((prop) => !prop.isPrefixed).map((prop) => prop.name.name).toSet();

    for (final name in requiredPropInfo.requiredPropNames) {
      if (presentPropNames.contains(name)) continue;

      final field = requiredPropInfo.requiredFieldsByName[name]!;
      if (isRequiredPropValidationDisabled(field)) {
        continue;
      }

      final requiredness = requiredPropInfo.propRequirednessByName[name]!;

      final sourcePropsClass = field.enclosingElement;
      if (sourcePropsClass is InterfaceElement) {
        if (forwardedProps != null && forwardedProps.definitelyForwardsPropsFrom(sourcePropsClass)) {
          continue;
        }
      }

      if (propsSetByFactory?.contains(name) ?? false) {
        continue;
      }

      reportAtNode(
        usage.builder,
        diagnosticCode: _codeForRequiredness(requiredness),
        arguments: ["'$name' from '${field.enclosingElement.name}'"],
      );
    }
  }
}
