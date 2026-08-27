import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/variadic_children.dart';

class VariadicChildrenFix extends ResolvedCorrectionProducer {
  static const _fixKind = FixKind(
    'over_react.fix.unwrapListLiteralChildren',
    200,
    'Unwrap children from unnecessary list literal',
  );

  VariadicChildrenFix({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => _fixKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final listNode = coveringNode;
    if (listNode is! ListLiteral) return;

    await builder.addDartFileEdit(file, (builder) {
      convertUsageListLiteralToVariadicChildren(builder, listNode);
    });
  }
}
