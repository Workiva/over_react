import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer_plugin/utilities/assist/assist.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_dart.dart';
import 'package:over_react_analyzer_plugin/src/component_usage.dart';
import 'package:over_react_analyzer_plugin/src/util/linked_edits.dart';
import 'package:over_react_analyzer_plugin/src/util/node.dart';

typedef BoilerplateLinkedEditFn = void Function(
  DartEditBuilder builder, {
  String groupName,
  String componentFactoryName,
  String Function({int? indent})? getComponentRenderReturnValueSrc,
});

class ExtractComponentAssist extends ResolvedCorrectionProducer {
  static const _assistKind = AssistKind('extractComponent', 32, 'Extract selection as a new UiComponent');

  ExtractComponentAssist({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  AssistKind get assistKind => _assistKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    if (selectionLength == 0) return;

    await _extractComponent(
      builder,
      linkedEditGroupName: 'orStless',
      addBoilerplateLinkedEditFn: addUiComponentBoilerplateLinkedEdit,
    );
  }

  Future<void> _extractComponent(
    ChangeBuilder builder, {
    required String linkedEditGroupName,
    required BoilerplateLinkedEditFn addBoilerplateLinkedEditFn,
  }) async {
    final usage = identifyUsage(node);
    if (usage == null) return;

    final content = unitResult.content;
    await builder.addDartFileEdit(file, (editBuilder) {
      editBuilder.addInsertion(content.length, (editBuilder) {
        editBuilder.write('\n');
        addBoilerplateLinkedEditFn(
          editBuilder,
          groupName: linkedEditGroupName,
          getComponentRenderReturnValueSrc: ({indent}) {
            return getNodeSource(
              usage.node,
              content,
              unitResult.lineInfo,
              indent: indent,
              firstLineIndent: 0,
            );
          },
        );
      });

      editBuilder.addReplacement(SourceRange(usage.node.offset, usage.node.length), (editBuilder) {
        editBuilder.addSimpleLinkedEdit(linkedEditGroupName, 'Foo');
        editBuilder.write('()()');
      });
    });
  }
}

class ExtractStatefulComponentAssist extends ResolvedCorrectionProducer {
  static const _assistKind = AssistKind('extractStatefulComponent', 32, 'Extract selection as a new UiStatefulComponent');

  ExtractStatefulComponentAssist({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  AssistKind get assistKind => _assistKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    if (selectionLength == 0) return;

    final usage = identifyUsage(node);
    if (usage == null) return;

    final content = unitResult.content;
    await builder.addDartFileEdit(file, (editBuilder) {
      editBuilder.addInsertion(content.length, (editBuilder) {
        editBuilder.write('\n');
        addUiStatefulComponentBoilerplateLinkedEdit(
          editBuilder,
          groupName: 'orStful',
          getComponentRenderReturnValueSrc: ({indent}) {
            return getNodeSource(
              usage.node,
              content,
              unitResult.lineInfo,
              indent: indent,
              firstLineIndent: 0,
            );
          },
        );
      });

      editBuilder.addReplacement(SourceRange(usage.node.offset, usage.node.length), (editBuilder) {
        editBuilder.addSimpleLinkedEdit('orStful', 'Foo');
        editBuilder.write('()()');
      });
    });
  }
}
