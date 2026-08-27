import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:over_react_analyzer_plugin/src/util/ast_util.dart';

class NonDefaultedPropFix extends ResolvedCorrectionProducer {
  static const _fixKind = FixKind(
    'over_react.fix.useDefaultedPropVariable',
    400,
    "Use local variable with default value",
  );

  NonDefaultedPropFix({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => _fixKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final propAccess = coveringNode;
    if (propAccess == null) return;

    final propName = _getPropName(propAccess);
    if (propName == null) return;

    final variableName = _findDefaultedVariableName(propAccess, propName);
    if (variableName == null) return;

    await builder.addDartFileEdit(file, (builder) {
      builder.addSimpleReplacement(
        SourceRange(propAccess.offset, propAccess.length),
        variableName,
      );
    });
  }

  String? _getPropName(AstNode node) {
    if (node is PrefixedIdentifier && node.prefix.name == 'props') {
      return node.identifier.name;
    }
    if (node is PropertyAccess) {
      final target = node.target;
      if (target is SimpleIdentifier && target.name == 'props') {
        return node.propertyName.name;
      }
    }
    return null;
  }

  String? _findDefaultedVariableName(AstNode propAccess, String propName) {
    final functionBody = propAccess.thisOrAncestorOfType<FunctionBody>();
    if (functionBody == null) return null;

    final declarations = <VariableDeclaration>[];
    functionBody.accept(_DefaultedPropScanner(declarations));

    for (final decl in declarations) {
      final initializer = decl.initializer;
      if (initializer is BinaryExpression &&
          initializer.operator.type == TokenType.QUESTION_QUESTION) {
        final parts = getSimpleTargetAndPropertyName(
          initializer.leftOperand,
          allowMethodInvocation: true,
        );
        if (parts != null && parts.item1.name == 'props' && parts.item2.name == propName) {
          return decl.name.lexeme;
        }
      }
    }
    return null;
  }
}

class _DefaultedPropScanner extends GeneralizingAstVisitor<void> {
  _DefaultedPropScanner(this.declarations);
  final List<VariableDeclaration> declarations;

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    if (node.initializer is BinaryExpression) {
      declarations.add(node);
    }
    super.visitVariableDeclaration(node);
  }
}
