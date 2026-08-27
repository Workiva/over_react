import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:over_react_analyzer_plugin/src/util/ast_util.dart';
import 'package:over_react_analyzer_plugin/src/util/function_components.dart';
import 'package:over_react_analyzer_plugin/src/util/node.dart';
import 'package:over_react_analyzer_plugin/src/util/util.dart';

class NonDefaultedPropRule extends AnalysisRule {
  NonDefaultedPropRule()
      : super(
          name: 'over_react_non_defaulted_prop',
          description: r'Use of non defaulted props in function components.',
        );

  static const code = LintCode(
    'over_react_non_defaulted_prop',
    "This prop is used directly. Did you mean to use the '{0}' local variable, which defaults that prop?",
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    final visitor = _NonDefaultedPropVisitor(this);
    registry.addCompilationUnit(this, visitor);
  }
}

class _NonDefaultedPropVisitor extends SimpleAstVisitor<void> {
  _NonDefaultedPropVisitor(this.rule);

  final NonDefaultedPropRule rule;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    final notUsingDefaults = <Tuple2<Expression, VariableDeclaration>>[];

    node.accept(FunctionComponentVisitor((component) {
      final visitor = NonDefaultedPropVisitor();
      component.body.accept(visitor);
      visitor.defaultedPropVariablesByPropName.forEach((propName, variable) {
        visitor.propAccessesByName[propName]
            ?.where((access) => !variable.containsEntity(access))
            .forEach((access) => notUsingDefaults.add(Tuple2(access, variable)));
      });
    }));

    for (final tuple in notUsingDefaults) {
      final access = tuple.item1;
      final variable = tuple.item2;

      final variableName = variable.name.lexeme;

      rule.reportAtNode(
        access,
        arguments: [variableName],
      );
    }
  }
}

class NonDefaultedPropVisitor extends GeneralizingAstVisitor<void> {
  final propAccessesByName = <String, List<Expression>>{};

  final defaultedPropVariablesByPropName = <String, VariableDeclaration>{};

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    super.visitVariableDeclaration(node);

    final initializer = node.initializer;
    if (initializer == null) return;

    if (initializer is BinaryExpression && initializer.operator.type == TokenType.QUESTION_QUESTION) {
      final parts = getSimpleTargetAndPropertyName(initializer.leftOperand, allowMethodInvocation: true);
      if (parts != null) {
        final targetName = parts.item1;
        if (targetName.name == 'props') {
          final propertyName = parts.item2;
          defaultedPropVariablesByPropName[propertyName.name] = node;
        }
      }
    }
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    super.visitPrefixedIdentifier(node);

    if (node.prefix.name == 'props') {
      propAccessesByName.putIfAbsent(node.identifier.name, () => []).add(node);
    }
  }

  @override
  void visitPropertyAccess(PropertyAccess node) {
    super.visitPropertyAccess(node);

    if (node.target.tryCast<SimpleIdentifier>()?.name == 'props') {
      propAccessesByName.putIfAbsent(node.propertyName.name, () => []).add(node);
    }
  }
}
