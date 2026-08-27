import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';
import 'package:over_react_analyzer_plugin/src/util/util.dart';

class ConsumedPropsReturnValueFix extends ResolvedCorrectionProducer {
  static const _fixKind = FixKind(
    'over_react.fix.convertToPropsMeta',
    200,
    'Convert to propsMeta.forMixins(...) syntax.',
  );

  ConsumedPropsReturnValueFix({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => _fixKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final listLiteral = coveringNode;
    if (listLiteral is! ListLiteral) return;
    if (listLiteral.elements.isEmpty) return;

    final elements = listLiteral.elements;
    final allForMixin = elements.every((element) =>
        element is MethodInvocation &&
        element.methodName.name == 'forMixin' &&
        element.realTarget.tryCast<Identifier>()?.name == 'propsMeta');
    if (!allForMixin) return;

    final consumedPropsDecl = listLiteral.thisOrAncestorOfType<MethodDeclaration>();
    if (consumedPropsDecl == null) return;

    await builder.addDartFileEdit(file, (builder) {
      builder.addReplacement(range.node(listLiteral), (builder) {
        var mixinList = elements
            .map((element) => (element as MethodInvocation).argumentList.arguments.firstOrNull?.toSource())
            .join(', ');
        if (elements.length > 1) {
          mixinList += ', ';
        }
        builder.write('propsMeta.forMixins({$mixinList})');
      });
      builder.format(range.node(consumedPropsDecl));
    });
  }
}
