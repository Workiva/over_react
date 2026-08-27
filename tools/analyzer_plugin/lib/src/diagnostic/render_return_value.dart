import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/invalid_child.dart';
import 'package:over_react_analyzer_plugin/src/util/constants.dart';
import 'package:over_react_analyzer_plugin/src/util/function_components.dart';
import 'package:over_react_analyzer_plugin/src/util/react_types.dart';
import 'package:over_react_analyzer_plugin/src/util/ast_util.dart';

class RenderReturnValueRule extends MultiAnalysisRule {
  RenderReturnValueRule()
      : super(
          name: 'over_react_render_return_value',
          description: r'Do not return unsupported types from the render method.',
        );

  static const invalidTypeErrorCode = LintCode(
    'over_react_invalid_render_return_type',
    "Invalid 'render()' return type: '{0}'.",
    severity: DiagnosticSeverity.ERROR,
    correctionMessage: 'Try returning one of the supported types: $supportedOverReactChildTypes.',
  );

  static const preferNullOverFalseErrorCode = LintCode(
    'over_react_prefer_null_over_false_render_return_type',
    r'Avoid returning false from the render method.',
    severity: DiagnosticSeverity.INFO,
    correctionMessage: 'Return null instead.',
  );

  @override
  List<LintCode> get diagnosticCodes => [invalidTypeErrorCode, preferNullOverFalseErrorCode];

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    final visitor = _RenderReturnValueVisitor(this, context);
    registry.addCompilationUnit(this, visitor);
  }
}

class _RenderReturnValueVisitor extends SimpleAstVisitor<void> {
  _RenderReturnValueVisitor(this.rule, this.context);

  final RenderReturnValueRule rule;
  final RuleContext context;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    final classComponentVisitor = ClassComponentRenderVisitor();
    node.accept(classComponentVisitor);
    final fnComponents = getAllFunctionComponents(node);

    final allReturnExpressions = <Expression>[
      ...classComponentVisitor.renderReturnExpressions,
      ...fnComponents.map((component) => component.body.returnExpressions).expand((i) => i),
    ];

    for (final returnExpression in allReturnExpressions) {
      final returnType = returnExpression.staticType;
      if (returnType == null || returnType is DynamicType || returnType.isDartCoreObject || returnType is VoidType) {
        continue;
      }

      validateReactChildType(returnType, context.typeSystem, context.typeProvider,
          onInvalidType: (invalidType) {
        rule.reportAtNode(
          returnExpression,
          diagnosticCode: RenderReturnValueRule.invalidTypeErrorCode,
          arguments: [returnType.getDisplayString()],
        );
      });

      if (returnType.isDartCoreBool && returnExpression is BooleanLiteral && returnExpression.value == false) {
        rule.reportAtNode(
          returnExpression,
          diagnosticCode: RenderReturnValueRule.preferNullOverFalseErrorCode,
        );
      }
    }
  }
}

class ClassComponentRenderVisitor extends SimpleAstVisitor<void> {
  final renderReturnExpressions = <Expression>[];

  @override
  void visitCompilationUnit(CompilationUnit node) {
    node.visitChildren(this);
  }

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    if (node.declaredFragment?.element.isComponentClass ?? false) {
      node.visitChildren(this);
    }
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    if (node.name.lexeme == 'render') {
      renderReturnExpressions.addAll(node.body.returnExpressions);
    }
  }
}
