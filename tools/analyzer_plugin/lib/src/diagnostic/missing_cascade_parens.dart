import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:over_react_analyzer_plugin/src/util/react_types.dart';

class MissingCascadeParensRule extends AnalysisRule {
  MissingCascadeParensRule()
      : super(
          name: 'over_react_missing_cascade_parens',
          description: r'Syntax errors around cascades',
        );

  static const code = LintCode(
    'over_react_missing_cascade_parens',
    "This component usage looks like it's missing parentheses.",
    correctionMessage: "Try adding parentheses around the cascaded props",
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    final visitor = _MissingCascadeParensVisitor(this);
    registry.addCascadeExpression(this, visitor);
  }
}

class _MissingCascadeParensVisitor extends SimpleAstVisitor<void> {
  _MissingCascadeParensVisitor(this.rule);

  final MissingCascadeParensRule rule;

  @override
  void visitCascadeExpression(CascadeExpression node) {
    if (node.target.staticType?.isPropsClass ?? false) {
      final parent = node.parent;
      if (parent is! ParenthesizedExpression) {
        rule.reportAtNode(node);
      }
    }
  }
}
