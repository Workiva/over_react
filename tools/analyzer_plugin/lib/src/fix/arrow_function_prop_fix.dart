import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';

class ArrowFunctionPropCascadeFix extends ResolvedCorrectionProducer {
  static const _fixKind = FixKind(
    'over_react.fix.wrapArrowFunctionInParens',
    200,
    'Wrap arrow function in parentheses',
  );

  ArrowFunctionPropCascadeFix({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => _fixKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final errorOffset = diagnosticOffset;
    final errorLength = diagnosticLength;
    if (errorOffset == null || errorLength == null) return;

    await builder.addDartFileEdit(file, (builder) {
      builder.addSimpleInsertion(errorOffset, '(');
      builder.addSimpleInsertion(errorOffset + errorLength, ')');
    });
  }
}
