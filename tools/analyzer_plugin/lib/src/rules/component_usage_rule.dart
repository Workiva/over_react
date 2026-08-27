import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:over_react_analyzer_plugin/src/component_usage.dart';

abstract class ComponentUsageRule extends AnalysisRule {
  ComponentUsageRule({required super.name, required super.description});

  void checkComponentUsage(
    RuleContext context,
    FluentComponentUsage usage,
    InvocationExpression node,
  );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _ComponentUsageRuleVisitor(this, context);
    registry.addFunctionExpressionInvocation(this, visitor);
    registry.addMethodInvocation(this, visitor);
  }
}

abstract class MultiComponentUsageRule extends MultiAnalysisRule {
  MultiComponentUsageRule({required super.name, required super.description});

  void checkComponentUsage(
    RuleContext context,
    FluentComponentUsage usage,
    InvocationExpression node,
  );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _MultiComponentUsageRuleVisitor(this, context);
    registry.addFunctionExpressionInvocation(this, visitor);
    registry.addMethodInvocation(this, visitor);
  }
}

class _ComponentUsageRuleVisitor extends SimpleAstVisitor<void> {
  _ComponentUsageRuleVisitor(this.rule, this.context);

  final ComponentUsageRule rule;
  final RuleContext context;

  @override
  void visitFunctionExpressionInvocation(FunctionExpressionInvocation node) {
    _check(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    _check(node);
  }

  void _check(InvocationExpression node) {
    final usage = getComponentUsage(node);
    if (usage != null) {
      rule.checkComponentUsage(context, usage, node);
    }
  }
}

class _MultiComponentUsageRuleVisitor extends SimpleAstVisitor<void> {
  _MultiComponentUsageRuleVisitor(this.rule, this.context);

  final MultiComponentUsageRule rule;
  final RuleContext context;

  @override
  void visitFunctionExpressionInvocation(FunctionExpressionInvocation node) {
    _check(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    _check(node);
  }

  void _check(InvocationExpression node) {
    final usage = getComponentUsage(node);
    if (usage != null) {
      rule.checkComponentUsage(context, usage, node);
    }
  }
}
