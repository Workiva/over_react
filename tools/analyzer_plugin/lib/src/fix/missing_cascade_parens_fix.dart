import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';

class MissingCascadeParensFix extends ResolvedCorrectionProducer {
  static const _fixKind = FixKind(
    'over_react.fix.addCascadeParens',
    400,
    'Add parentheses around props cascade',
  );

  MissingCascadeParensFix({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => _fixKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final cascade = coveringNode;
    if (cascade is! CascadeExpression) return;

    final parent = cascade.parent;
    InvocationExpression? invocation;
    if (parent is InvocationExpression) {
      invocation = parent;
    } else if (parent is ArgumentList && parent.parent is InvocationExpression) {
      invocation = parent.parent as InvocationExpression;
    }

    final insertEnd = invocation?.argumentList.offset ?? cascade.end;

    await builder.addDartFileEdit(file, (builder) {
      builder.addSimpleInsertion(cascade.offset, '(');
      builder.addSimpleInsertion(insertEnd, ')');
    });
  }
}
