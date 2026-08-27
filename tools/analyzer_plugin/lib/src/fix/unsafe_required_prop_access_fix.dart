import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';

class UnsafeRequiredPropAccessFix extends ResolvedCorrectionProducer {
  static const _fixKind = FixKind(
    'over_react.fix.useGetRequiredPropOrNull',
    200,
    "Use 'getRequiredPropOrNull' to safely access the prop.",
  );

  UnsafeRequiredPropAccessFix({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => _fixKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final prop = coveringNode;
    if (prop is! SimpleIdentifier) return;

    final propName = prop.name;

    final parent = prop.parent;
    AstNode nodeToReplace;
    if (parent is PrefixedIdentifier && parent.identifier == prop) {
      nodeToReplace = parent;
    } else if (parent is PropertyAccess && parent.propertyName == prop) {
      nodeToReplace = parent;
    } else {
      nodeToReplace = prop;
    }

    await builder.addDartFileEdit(file, (builder) {
      builder.addSimpleReplacement(
        range.node(nodeToReplace),
        'getRequiredPropOrNull((p) => p.$propName)',
      );
    });
  }
}
