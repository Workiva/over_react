import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:over_react_analyzer_plugin/src/fluent_interface_util/builder_invocation.dart';

class RenderReturnValueAddInvocationFix extends ResolvedCorrectionProducer {
  static const _fixKind = FixKind(
    'over_react.fix.addRenderReturnInvocation',
    200,
    missingBuilderFixMessage,
  );

  RenderReturnValueAddInvocationFix({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => _fixKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final targetNode = coveringNode;
    if (targetNode is! Expression) return;
    if (!couldBeMissingBuilderInvocation(targetNode)) return;

    await builder.addDartFileEdit(file, (builder) {
      buildMissingInvocationEdits(targetNode, builder);
    });
  }
}

class RenderReturnValueFalseToNullFix extends ResolvedCorrectionProducer {
  static const _fixKind = FixKind(
    'over_react.fix.replaceFalseWithNull',
    200,
    'Replace false with null',
  );

  RenderReturnValueFalseToNullFix({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => _fixKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final targetNode = coveringNode;
    if (targetNode is! BooleanLiteral) return;
    if (targetNode.value != false) return;

    await builder.addDartFileEdit(file, (builder) {
      builder.addSimpleReplacement(
        SourceRange(targetNode.offset, targetNode.length),
        'null',
      );
    });
  }
}
