import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/variadic_children.dart';

class IteratorKeyListLiteralFix extends ResolvedCorrectionProducer {
  static const _fixKind = FixKind(
    'over_react.fix.unwrapListLiteralToVariadic',
    200,
    'Unwrap children from unnecessary list literal',
  );

  IteratorKeyListLiteralFix({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => _fixKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final targetNode = coveringNode;
    if (targetNode is! InvocationExpression) return;

    final parent = targetNode.parent;
    if (parent is! ArgumentList) return;

    final grandParent = parent.parent;
    if (grandParent is! InvocationExpression) return;

    final arguments = grandParent.argumentList.arguments;
    final listArg = arguments.whereType<ListLiteral>().firstOrNull;
    if (listArg == null) return;

    await builder.addDartFileEdit(file, (builder) {
      convertUsageListLiteralToVariadicChildren(builder, listArg);
    });
  }
}
