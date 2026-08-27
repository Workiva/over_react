import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';

class PropTypesReturnValueFix extends ResolvedCorrectionProducer {
  static const _fixKind = FixKind(
    'over_react.fix.returnInsteadOfThrow',
    200,
    'Return the error instead of throwing it',
  );

  PropTypesReturnValueFix({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => _fixKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    var targetNode = coveringNode;
    if (targetNode is ThrowExpression) {
      final throwKw = targetNode.throwKeyword;
      await builder.addDartFileEdit(file, (builder) {
        builder.addSimpleReplacement(
          SourceRange(throwKw.offset, throwKw.length),
          'return',
        );
      });
      return;
    }

    // The diagnostic is reported at the throw keyword offset/length,
    // so the covering node might be the keyword token's node.
    // Walk up to find ThrowExpression.
    targetNode = targetNode?.thisOrAncestorOfType<ThrowExpression>();
    if (targetNode is ThrowExpression) {
      final throwKw = targetNode.throwKeyword;
      await builder.addDartFileEdit(file, (builder) {
        builder.addSimpleReplacement(
          SourceRange(throwKw.offset, throwKw.length),
          'return',
        );
      });
    }
  }
}
