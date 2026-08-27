import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';

class ForwardOnlyDomPropsFix extends ResolvedCorrectionProducer {
  static const _fixKind = FixKind(
    'over_react.fix.useAddUnconsumedDomProps',
    200,
    'Use addUnconsumedDomProps',
  );

  ForwardOnlyDomPropsFix({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => _fixKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final targetNode = coveringNode;
    if (targetNode is SimpleIdentifier && targetNode.name == 'addUnconsumedProps') {
      await builder.addDartFileEdit(file, (builder) {
        builder.addSimpleReplacement(
          SourceRange(targetNode.offset, targetNode.length),
          'addUnconsumedDomProps',
        );
      });
    }
  }
}
