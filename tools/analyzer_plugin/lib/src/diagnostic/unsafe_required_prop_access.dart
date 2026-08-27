import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';
import 'package:over_react_analyzer_plugin/src/util/ast_util.dart';
import 'package:over_react_analyzer_plugin/src/util/is_props_from_render.dart';
import 'package:over_react_analyzer_plugin/src/util/react_types.dart';
import 'package:over_react_analyzer_plugin/src/util/util.dart';

class UnsafeRequiredPropAccessRule extends AnalysisRule {
  UnsafeRequiredPropAccessRule()
      : super(
          name: 'over_react_unsafe_required_prop_access',
          description: r"Do not unsafely access required props when they're not guaranteed to be present.",
        );

  static const code = LintCode(
    'over_react_unsafe_required_prop_access',
    "Accessing required prop '{0}' on a potentially incomplete props map can throw.",
    correctionMessage: "Use 'getRequiredProp' or 'getRequiredPropOrNull' to safely access the prop,"
        " or wrap this read in a 'containsProp' check.",
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    if (context.isInTestDirectory) return;
    registry.addCompilationUnit(this, _UnsafeRequiredPropAccessVisitor(this));
  }
}

class _UnsafeRequiredPropAccessVisitor extends SimpleAstVisitor<void> {
  _UnsafeRequiredPropAccessVisitor(this.rule);

  final UnsafeRequiredPropAccessRule rule;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    final requiredPropReads = <LateRequiredPropRead>[];
    node.accept(LateRequiredPropReadVisitor(requiredPropReads.add));

    final _cacheByElement = <Element, bool>{};
    bool cachedIsComponentProps(Expression target) {
      final element = target.tryCast<Identifier>()?.element;
      return element != null
          ? _cacheByElement.putIfAbsent(element, () => isPropsFromRender(target))
          : isPropsFromRender(target);
    }

    for (final requiredPropRead in requiredPropReads) {
      if (cachedIsComponentProps(requiredPropRead.realTarget)) continue;
      if (_isPropsSafeUtilityMethodArg(requiredPropRead.realTarget)) continue;
      if (_isSafeDueToContainsPropCheck(requiredPropRead)) continue;
      if (_isWithinLifecycleMethodWithPropsArg(requiredPropRead)) continue;
      if (_isProbablyWithinMemoAreEqualFunction(requiredPropRead)) continue;

      final prop = requiredPropRead.prop;
      rule.reportAtNode(prop, arguments: [prop.name]);
    }
  }
}

bool _isWithinLifecycleMethodWithPropsArg(LateRequiredPropRead read) {
  final lifecycleMethod = read.node.thisOrAncestorOfType<MethodDeclaration>();
  if (lifecycleMethod == null) return false;

  return const {
    'propTypes',
    'componentDidUpdate',
    'componentWillReceiveProps',
    'componentWillReceivePropsWithContext',
    'componentWillUpdate',
    'getDerivedStateFromProps',
    'getSnapshotBeforeUpdate',
    'shouldComponentUpdate',
    'shouldComponentUpdateWithContext',
  }.contains(lifecycleMethod.name.lexeme);
}

bool _isProbablyWithinMemoAreEqualFunction(LateRequiredPropRead read) {
  final functionExpression = read.node.thisOrAncestorOfType<FunctionExpression>();
  if (functionExpression == null) return false;

  final functionParent = functionExpression.parent;

  if (functionParent is NamedArgument) {
    return functionParent.name.lexeme == 'areEqual' &&
        functionParent.parent?.tryCast<ArgumentList>()?.parent?.tryCast<MethodInvocation>()?.methodName.name == 'memo';
  }

  String functionName;
  bool isTopLevelDeclaration;
  if (functionParent is FunctionDeclaration) {
    functionName = functionParent.name.lexeme;
    isTopLevelDeclaration = functionParent.parent is CompilationUnit;
  } else if (functionParent is VariableDeclaration && functionParent.initializer == functionExpression) {
    functionName = functionParent.name.lexeme;
    isTopLevelDeclaration = functionParent.parent?.parent is TopLevelVariableDeclaration;
  } else {
    return false;
  }
  if (isTopLevelDeclaration) {
    return _memoAreEqualNamePattern.hasMatch(functionName);
  }

  return false;
}

final _memoAreEqualNamePattern = RegExp(r'[aA]reEqual');

bool _isPropsSafeUtilityMethodArg(Expression target) {
  if (target is! Identifier) return false;

  final staticElement = target.element;
  if (staticElement is! FormalParameterElement) return false;

  final parameter = lookUpParameter(staticElement, target.root);
  if (parameter == null) return false;

  final methodCallReceivingFunction = parameter
      .thisOrAncestorOfType<FormalParameterList>()
      ?.parent
      .tryCast<FunctionExpression>()
      ?.parent
      .tryCast<ArgumentList>()
      ?.parent
      .tryCast<MethodInvocation>();
  if (methodCallReceivingFunction == null) return false;

  return const {
    'getPropKey',
    'keyForProp',
    'containsProp',
    'getRequiredProp',
    'getRequiredPropOrNull',
  }.contains(methodCallReceivingFunction.methodName.name);
}

bool _isSafeDueToContainsPropCheck(LateRequiredPropRead propRead) {
  for (final ancestor in propRead.node.ancestors) {
    if (ancestor is FunctionBody) return false;
    if (ancestor is IfStatement) {
      if (ancestor.thenStatement.containsRangeOf(propRead.node) && ancestor.caseClause == null) {
        if (_conditionGuaranteesContainsProp(ancestor.expression, propRead)) return true;
      }
    }
  }
  return false;
}

bool _conditionGuaranteesContainsProp(Expression condition, LateRequiredPropRead propRead) {
  if (condition is BinaryExpression && condition.operator.type == TokenType.AMPERSAND_AMPERSAND) {
    return _conditionGuaranteesContainsProp(condition.leftOperand, propRead) ||
        _conditionGuaranteesContainsProp(condition.rightOperand, propRead);
  }

  if (condition is MethodInvocation && !condition.isCascaded && condition.methodName.name == 'containsProp') {
    final containsPropCall = condition;
    return _hasSameNonNullStaticElement(containsPropCall.realTarget, propRead.realTarget) &&
        _hasSameNonNullStaticElement(propRead.prop, _getPropBeingCheckedInContainsProp(containsPropCall));
  } else {
    return false;
  }
}

bool _hasSameNonNullStaticElement(Expression? a, Expression? b) {
  final elementA = a.tryCast<Identifier>()?.element;
  final elementB = b.tryCast<Identifier>()?.element;
  return elementA != null && elementB != null && elementA == elementB;
}

SimpleIdentifier? _getPropBeingCheckedInContainsProp(MethodInvocation containsPropCall) {
  final propAccess = containsPropCall.argumentList.arguments.firstOrNull
      .tryCast<FunctionExpression>()
      ?.body
      .returnExpressions
      .singleOrNull;
  if (propAccess == null) return null;

  return getSimpleTargetAndPropertyName(propAccess, allowMethodInvocation: false)?.item2;
}

class LateRequiredPropRead {
  final Expression node;
  final Expression realTarget;
  final SimpleIdentifier prop;
  final AssignmentExpression? compoundAssignment;

  bool get isCompoundAssignment => compoundAssignment != null;

  LateRequiredPropRead({
    required this.node,
    required this.realTarget,
    required this.prop,
    required this.compoundAssignment,
  });
}

class LateRequiredPropReadVisitor extends RecursiveAstVisitor<void> {
  final void Function(LateRequiredPropRead) onRead;

  LateRequiredPropReadVisitor(this.onRead);

  @override
  void visitComment(Comment node) {}

  @override
  void visitPropertyAccess(PropertyAccess node) {
    super.visitPropertyAccess(node);

    final staticElement = node.propertyName.element ?? _getElementFromParentAssignment(node);
    if (staticElement == null) return;

    _handlePrefixedOrPropertyAccess(
      node: node,
      target: node.realTarget,
      property: node.propertyName,
      propertyElement: staticElement,
    );
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    super.visitPrefixedIdentifier(node);

    final staticElement = node.identifier.element ?? _getElementFromParentAssignment(node);
    if (staticElement == null) return;

    _handlePrefixedOrPropertyAccess(
      node: node,
      target: node.prefix,
      property: node.identifier,
      propertyElement: staticElement,
    );
  }

  static Element? _getElementFromParentAssignment(Expression node) {
    final parent = node.parent;
    if (parent is AssignmentExpression && parent.leftHandSide == node) {
      return parent.readElement ?? parent.writeElement;
    }
    return null;
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    super.visitMethodInvocation(node);

    final realTarget = node.realTarget;
    if (realTarget == null) return;

    final staticElement = node.methodName.element;
    if (staticElement == null) return;

    _handlePrefixedOrPropertyAccess(
      node: node,
      target: realTarget,
      property: node.methodName,
      propertyElement: staticElement,
    );
  }

  void _handlePrefixedOrPropertyAccess({
    required Expression node,
    required Expression target,
    required SimpleIdentifier property,
    required Element propertyElement,
  }) {
    final fieldElement = propertyElement.tryCast<FieldElement>() ??
        propertyElement.tryCast<PropertyAccessorElement>()?.variable.tryCast<FieldElement>();
    if (fieldElement == null) return;

    if (!_isLateRequiredProp(fieldElement)) return;

    final parent = node.parent;
    if (parent is AssignmentExpression && parent.leftHandSide == node) {
      final isCompoundAssignment = parent.readElement != null;
      if (isCompoundAssignment) {
        onRead(LateRequiredPropRead(node: node, realTarget: target, prop: property, compoundAssignment: parent));
      }
    } else {
      onRead(LateRequiredPropRead(node: node, realTarget: target, prop: property, compoundAssignment: null));
    }
  }
}

bool _isLateRequiredProp(FieldElement propertyElement) {
  if (!propertyElement.isLate || propertyElement.isStatic) return false;

  final enclosingClass = propertyElement.enclosingElement.tryCast<InterfaceElement>();
  if (enclosingClass == null) return false;

  if (!(enclosingClass.name?.contains('Props') ?? false) || !enclosingClass.isPropsClass) {
    return false;
  }

  return true;
}
