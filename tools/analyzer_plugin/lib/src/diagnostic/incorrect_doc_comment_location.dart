import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:over_react_analyzer_plugin/src/over_react_builder_parsing.dart' as orbp;

class IncorrectDocCommentLocationRule extends AnalysisRule {
  IncorrectDocCommentLocationRule()
      : super(
          name: 'over_react_incorrect_doc_comment_location',
          description: r'Place documentation comments above component factories.',
        );

  static const code = LintCode(
    'over_react_incorrect_doc_comment_location',
    "This class is documented, but the more-commonly used component factory is not.",
    severity: DiagnosticSeverity.INFO,
    correctionMessage:
        'Place documentation comments above the UiFactory instead so that consumers can see them when consuming them.',
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    final visitor = _IncorrectDocCommentLocationVisitor(this, context);
    registry.addCompilationUnit(this, visitor);
  }
}

class _IncorrectDocCommentLocationVisitor extends SimpleAstVisitor<void> {
  _IncorrectDocCommentLocationVisitor(this.rule, this.context);

  final IncorrectDocCommentLocationRule rule;
  final RuleContext context;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    final declarations = orbp.parseDeclarations(node, null);

    for (final decl in declarations) {
      if (decl is orbp.PropsMapViewOrFunctionComponentDeclaration) continue;

      final factories = decl.members.whereType<orbp.BoilerplateFactory>();

      if (factories.isNotEmpty) {
        final factory = factories.first.node;
        for (final member in decl.members) {
          final docComment = member.node.documentationComment;

          if (docComment != null && member is! orbp.BoilerplateFactory && factory.documentationComment == null) {
            rule.reportAtNode(docComment);
          }
        }
      }
    }
  }
}
