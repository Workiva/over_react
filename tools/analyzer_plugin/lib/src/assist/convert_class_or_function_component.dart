import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer_plugin/utilities/assist/assist.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';
import 'package:over_react_analyzer_plugin/src/indent_util.dart';
import 'package:over_react_analyzer_plugin/src/util/function_components.dart';
import 'package:over_react_analyzer_plugin/src/util/util.dart';

class ConvertToFunctionComponentAssist extends ResolvedCorrectionProducer {
  static const _assistKind = AssistKind('convertToFunction', 40, 'Convert to function component');

  ConvertToFunctionComponentAssist({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  AssistKind get assistKind => _assistKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final closestClass = node.thisOrAncestorOfType<ClassDeclaration>();
    if (closestClass == null) return;

    if (!closestClass.namePart.typeName.lexeme.endsWith('Component')) return;

    final name = closestClass.namePart.typeName.lexeme.substring(
        0, closestClass.namePart.typeName.lexeme.length - 'Component'.length);
    final generatedFactoryConfigName = '_\$${name}Config';

    final factory = node
        .thisOrAncestorOfType<CompilationUnit>()
        ?.declarations
        .whereType<TopLevelVariableDeclaration>()
        .expand((element) => element.variables.variables)
        .firstWhere((element) => element.name.lexeme == name);
    if (factory == null) return;

    final factoryDecl = factory.thisOrAncestorOfType<TopLevelVariableDeclaration>()!;
    final factoryInitializer = factory.initializer;
    if (factoryInitializer == null) return;

    final render = closestClass.body.members
        .whereType<MethodDeclaration>()
        .firstWhereOrNull((m) => m.name.lexeme == 'render');
    if (render == null) return;

    final renderBody = render.body;
    if (renderBody is EmptyFunctionBody) return;

    final getSource = unitResult.content.substring;

    const classMemberIndent = '  ';
    const functionComponentBodyIndent = '    ';

    late String newRenderSource;
    if (renderBody is BlockFunctionBody) {
      newRenderSource = getSource(renderBody.block.leftBracket.end, renderBody.block.rightBracket.offset);
    } else if (renderBody is ExpressionFunctionBody) {
      final bodyExpressionSource = getSource(renderBody.expression.offset, renderBody.expression.end);
      newRenderSource = '\n${functionComponentBodyIndent}return $bodyExpressionSource;\n';
    } else {
      newRenderSource = getSource(renderBody.offset, renderBody.end);
    }

    final otherMethodsSources = closestClass.body.members
        .where((member) => member != render)
        .map((e) => classMemberIndent + getSource(e.offset, e.end))
        .map((e) => e.split('\n').map((e) => '  $e').join('\n'))
        .join('\n\n');

    if (otherMethodsSources.isNotEmpty) {
      newRenderSource = '\n$otherMethodsSources\n$newRenderSource';
    }

    await builder.addGenericFileEdit(file, (editBuilder) {
      editBuilder.addSimpleReplacement(range.node(closestClass), '');
      editBuilder.addSimpleReplacement(
          range.node(factoryInitializer),
          'uiFunction(\n'
          '  (props) {$newRenderSource},\n'
          '  $generatedFactoryConfigName, // ignore:undefined_identifier\n'
          ')');

      final comment = factoryDecl.semicolon.next?.precedingComments;
      if (comment != null && isSameLine(unitResult.lineInfo, comment.offset, factoryDecl.semicolon.end)) {
        if (unitResult.content.substring(comment.offset, comment.end).contains('undefined_identifier')) {
          editBuilder.addSimpleReplacement(range.token(comment), '');
        }
      }
    });
  }
}

class ConvertToClassComponentAssist extends ResolvedCorrectionProducer {
  static const _assistKind = AssistKind('convertToClass', 40, 'Convert to class component');

  ConvertToClassComponentAssist({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  AssistKind get assistKind => _assistKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final closestFunctionComponent = getClosestFunctionComponent(node);
    if (closestFunctionComponent == null) return;

    final factory = closestFunctionComponent.factoryVariable;
    if (factory == null) return;

    final functionComponentBody = closestFunctionComponent.body;
    final factoryInitializer = factory.initializer!;

    final name = factory.name.lexeme;
    final componentClassName = '${name}Component';
    final generatedFactoryName = '_\$$name';
    final propsClassName = '${name}Props';

    final renderSource = unitResult.content.substring(functionComponentBody.offset,
        functionComponentBody.tryCast<ExpressionFunctionBody>()?.semicolon?.offset ?? functionComponentBody.end);

    await builder.addGenericFileEdit(file, (editBuilder) {
      editBuilder.addSimpleReplacement(range.node(factoryInitializer), 'castUiFactory($generatedFactoryName)');

      final insertionLocation = (node
                  .thisOrAncestorOfType<CompilationUnit>()
                  ?.declarations
                  .whereType<ClassDeclaration>()
                  .firstWhereOrNull((element) => element.namePart.typeName.lexeme == propsClassName)
                      as CompilationUnitMember? ??
              factoryInitializer.thisOrAncestorOfType<CompilationUnitMember>()!)
          .end;

      final needsSemicolon = functionComponentBody is ExpressionFunctionBody;

      editBuilder.addSimpleInsertion(
          insertionLocation,
          '\n\nclass $componentClassName extends UiComponent2<$propsClassName> {\n'
          '  @override\n'
          '  render() $renderSource${needsSemicolon ? ';' : ''}\n'
          '}');
    });
  }
}
