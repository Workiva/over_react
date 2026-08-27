import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:over_react_analyzer_plugin/src/util/react_types.dart';
import 'package:over_react_analyzer_plugin/src/util/ast_util.dart';
import 'package:over_react_analyzer_plugin/src/util/util.dart';

class ConsumedPropsReturnValueRule extends AnalysisRule {
  ConsumedPropsReturnValueRule()
      : super(
          name: 'over_react_consumed_props_return_value',
          description: r'Avoid using list literals to define consumed prop keys.',
        );

  static const code = LintCode(
    'over_react_consumed_props_return_value',
    r'Avoid using list literals to define consumed prop keys.',
    severity: DiagnosticSeverity.INFO,
    correctionMessage: 'Use propsMeta.forMixins(...) instead.',
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    final visitor = _ConsumedPropsReturnValueVisitor(this);
    registry.addClassDeclaration(this, visitor);
    registry.addMixinDeclaration(this, visitor);
  }
}

class _ConsumedPropsReturnValueVisitor extends SimpleAstVisitor<void> {
  _ConsumedPropsReturnValueVisitor(this.rule);

  final ConsumedPropsReturnValueRule rule;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    if (node.declaredFragment?.element.isComponentClass ?? false) {
      _checkMembers(node.body.members);
    }
  }

  @override
  void visitMixinDeclaration(MixinDeclaration node) {
    if (node.declaredFragment?.element.isComponentClass ?? false) {
      _checkMembers(node.body.members);
    }
  }

  void _checkMembers(List<ClassMember> members) {
    for (final member in members) {
      if (member is MethodDeclaration && member.name.lexeme == 'consumedProps') {
        final expression = member.body.returnExpressions.firstOrNull;
        if (expression is ListLiteral && expression.elements.isNotEmpty) {
          final elements = expression.elements;
          final shouldAddError = elements.every((element) =>
              element is MethodInvocation &&
              element.methodName.name == 'forMixin' &&
              element.realTarget.tryCast<Identifier>()?.name == 'propsMeta');
          if (shouldAddError) {
            rule.reportAtNode(expression);
          }
        }
      }
    }
  }
}
