import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer_plugin/utilities/assist/assist.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';
import 'package:collection/collection.dart' show IterableExtension;
import 'package:over_react_analyzer_plugin/src/indent_util.dart';
import 'package:over_react_analyzer_plugin/src/over_react_builder_parsing.dart' as orbp;
import 'package:over_react_analyzer_plugin/src/util/boilerplate_assist_apis.dart';

class MakeStatefulAssist extends ResolvedCorrectionProducer with ComponentDeclarationAssistApi {
  static const _assistKind = AssistKind('makeStateful', 30, 'Make component stateful');

  MakeStatefulAssist({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  AssistKind get assistKind => _assistKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    if (!initializeAssistApi(unitResult.content)) return;

    final newComponentBaseClass = _getNewBase(componentSupertypeNode.name.lexeme);
    if (newComponentBaseClass == null) return;

    // Only offer "make stateful" when the component is stateless
    if (state != null) return;

    await builder.addDartFileEdit(file, (editBuilder) {
      final defaultProps = componentDeclaration!.component.nodeHelper.members.firstWhereOrNull((member) {
        return member is MethodDeclaration && member.declaredFragment?.element.name == 'defaultProps';
      });

      const indent = '  ';

      final insertionOffset = defaultProps != null
          ? componentSourceFile.getOffsetForLineAfter(defaultProps.end)
          : componentSourceFile.getOffsetForLineAfter(componentDeclaration!.component.nodeHelper.node.offset);

      editBuilder.addInsertion(insertionOffset, (editBuilder) {
        if (defaultProps != null) editBuilder.write('\n');
        editBuilder.write('$indent@override');
        editBuilder.write('\n${indent}get initialState => (newState());\n');
        editBuilder.write(!componentSourceFile.hasEmptyLineAfter(insertionOffset) ? '\n' : '');
      });

      editBuilder.addInsertion(componentSourceFile.getOffsetForLineAfter(props.either.nodeHelper.node.end), (editBuilder) {
        editBuilder.write('\nmixin ${normalizedComponentName}State on UiState {}\n');
      });

      editBuilder.addReplacement(range.node(componentSupertypeNode), (editBuilder) {
        editBuilder.write('$newComponentBaseClass<${props.either.name.name}, ${normalizedComponentName}State>');
      });
    });
  }
}

class MakeStatelessAssist extends ResolvedCorrectionProducer with ComponentDeclarationAssistApi {
  static const _assistKind = AssistKind('makeStateless', 30, 'Make component stateless');

  MakeStatelessAssist({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  AssistKind get assistKind => _assistKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    if (!initializeAssistApi(unitResult.content)) return;

    final newComponentBaseClass = _getNewBase(componentSupertypeNode.name.lexeme);
    if (newComponentBaseClass == null) return;

    // Only offer "make stateless" when the component is stateful
    if (state == null) return;

    await builder.addDartFileEdit(file, (editBuilder) {
      final initialState = componentDeclaration!.component.nodeHelper.members.firstWhereOrNull((member) {
        return member is MethodDeclaration && member.declaredFragment?.element.name == 'initialState';
      });

      editBuilder.addDeletion(componentSourceFile.getEncompassingRangeFor(state!.either.nodeHelper.node));

      editBuilder.addReplacement(range.node(componentSupertypeNode), (editBuilder) {
        editBuilder.write('$newComponentBaseClass<${normalizedComponentName}Props>');
      });

      if (initialState != null) {
        if (componentSourceFile.hasEmptyLineBefore(initialState.offset)) {
          editBuilder.addDeletion(componentSourceFile.getEncompassingRangeFor(initialState));
        } else {
          editBuilder.addDeletion(componentSourceFile.getPreciseRangeFor(initialState));
        }
      }
    });
  }
}

String? _getNewBase(String oldBase) {
  const baseMapping = {
    'UiComponent2': 'UiStatefulComponent2',
    'FluxUiComponent2': 'FluxUiStatefulComponent2',
  };

  return baseMapping[oldBase] ?? baseMapping.keys.firstWhereOrNull((key) => baseMapping[key] == oldBase);
}
