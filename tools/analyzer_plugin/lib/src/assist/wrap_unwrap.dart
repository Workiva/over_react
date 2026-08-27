import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer_plugin/utilities/assist/assist.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';
import 'package:over_react_analyzer_plugin/src/component_usage.dart';
import 'package:over_react_analyzer_plugin/src/indent_util.dart';

class WrapInElementAssist extends ResolvedCorrectionProducer {
  static const _assistKind = AssistKind('wrapInElement', 30, 'Wrap selection with another ReactElement');

  WrapInElementAssist({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  AssistKind get assistKind => _assistKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final usage = identifyUsage(node);
    if (usage == null) return;

    final content = unitResult.content;
    final widgetSrc = content.substring(usage.node.offset, usage.node.end);
    final widgetSrcIndentedOneLevel = widgetSrc.split('\n').map((line) => '  $line').join('\n');
    final widgetIndent = getIndent(content, unitResult.lineInfo, usage.node.offset);

    await builder.addDartFileEdit(file, (editBuilder) {
      editBuilder.addReplacement(range.node(usage.node), (editBuilder) {
        editBuilder.addSimpleLinkedEdit('COMPONENT', 'component');
        editBuilder.write('()');
        editBuilder.selectHere();
        editBuilder.write('(\n$widgetIndent');
        editBuilder.write(widgetSrcIndentedOneLevel);
        editBuilder.write(',');
        editBuilder.selectHere();
        editBuilder.write('\n$widgetIndent)');
      });
    });
  }
}
