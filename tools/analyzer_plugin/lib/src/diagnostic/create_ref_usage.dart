import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:over_react_analyzer_plugin/src/util/function_components.dart';
import 'package:over_react_analyzer_plugin/src/util/react_types.dart';

class CreateRefUsageRule extends AnalysisRule {
  CreateRefUsageRule()
      : super(
          name: 'over_react_create_ref_usage',
          description: r'Prefer useRef over createRef within function components.',
        );

  static const code = LintCode(
    'over_react_create_ref_usage',
    "Prefer useRef over createRef within function components.",
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    final visitor = _CreateRefUsageVisitor(this);
    registry.addCompilationUnit(this, visitor);
  }
}

class _CreateRefUsageVisitor extends SimpleAstVisitor<void> {
  _CreateRefUsageVisitor(this.rule);

  final CreateRefUsageRule rule;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    for (final component in getAllFunctionComponents(node)) {
      final visitor = _CreateRefInvocationVisitor();
      component.body.accept(visitor);
      for (final createRefInvocation in visitor.createRefInvocations) {
        rule.reportAtNode(createRefInvocation);
      }
    }
  }
}

class _CreateRefInvocationVisitor extends GeneralizingAstVisitor<void> {
  final createRefInvocations = <SimpleIdentifier>[];

  @override
  void visitMethodInvocation(MethodInvocation node) {
    super.visitMethodInvocation(node);
    final methodName = node.methodName;
    final uri = methodName.element?.firstFragment.libraryFragment?.source.uri;

    if (methodName.name == 'createRef' && uri != null && isUriWithinPackage(uri, 'over_react')) {
      createRefInvocations.add(methodName);
    }
  }
}
