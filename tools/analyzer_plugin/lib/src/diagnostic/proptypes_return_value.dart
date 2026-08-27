import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/visitors/proptypes_visitors.dart';
import 'package:over_react_analyzer_plugin/src/util/ast_util.dart';

class PropTypesReturnValueRule extends AnalysisRule {
  PropTypesReturnValueRule()
      : super(
          name: 'over_react_proptypes_do_not_throw',
          description: r'Avoid throwing errors within propTypes.',
        );

  static const code = LintCode(
    'over_react_proptypes_do_not_throw',
    "propTypes errors are expected to be returned, not thrown.",
    severity: DiagnosticSeverity.WARNING,
    correctionMessage: 'Return the error instead of throwing it.',
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    final visitor = _PropTypesReturnValueVisitor(this);
    registry.addCompilationUnit(this, visitor);
  }
}

class _PropTypesReturnValueVisitor extends SimpleAstVisitor<void> {
  _PropTypesReturnValueVisitor(this.rule);

  final PropTypesReturnValueRule rule;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    final visitor = PropTypesVisitor();
    node.accept(visitor);
    final throwExpressionsForPropKey = [
      ...visitor.mapVisitor.values.map((value) => allDescendantsOfType<ThrowExpression>(value)).toList(),
    ];

    for (final throwExpressions in throwExpressionsForPropKey) {
      for (final throwExpression in throwExpressions) {
        rule.reportAtOffset(throwExpression.throwKeyword.offset, throwExpression.throwKeyword.length);
      }
    }
  }
}

class PropTypeFunctionBlockVisitor extends RecursiveAstVisitor<void> {
  final List<ThrowExpression> throwExpressions = [];

  @override
  void visitExpressionStatement(ExpressionStatement node) {
    throwExpressions.addAll(node.childEntities.whereType<ThrowExpression>());
  }
}
