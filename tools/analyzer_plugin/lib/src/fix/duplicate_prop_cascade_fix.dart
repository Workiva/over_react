import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:collection/collection.dart';
import 'package:over_react_analyzer_plugin/src/component_usage.dart';
import 'package:over_react_analyzer_plugin/src/fluent_interface_util/cascade_edits.dart';

class DuplicatePropCascadeFix extends ResolvedCorrectionProducer {
  static const _fixKind = FixKind(
    'over_react.fix.removeDuplicatePropCascade',
    200,
    'Remove duplicate prop keys / values',
  );

  DuplicatePropCascadeFix({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => _fixKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final invocation = node.thisOrAncestorOfType<InvocationExpression>();
    if (invocation == null) return;
    final usage = getComponentUsage(invocation);
    if (usage == null) return;

    final errorOffset = diagnosticOffset;
    if (errorOffset == null) return;

    final propUsagesByName = groupBy<PropAssignment, String>(usage.cascadedProps, (prop) {
      final prefix = prop.prefix;
      if (prefix != null && prefix.name != 'dom') {
        return '${prefix.name}.${prop.name.name}';
      }
      final enclosingElementName = prop.staticElement?.enclosingElement?.name ?? '';
      if (['DomPropsMixin', 'UbiquitousDomPropsMixin'].contains(enclosingElementName)) {
        return prop.name.name;
      }
      return '$enclosingElementName.${prop.name.name}';
    });

    final propUsagesWithDuplicates = propUsagesByName.values.where((usages) => usages.length > 1);
    for (final propUsages in propUsagesWithDuplicates) {
      final matchingProp = propUsages.firstWhereOrNull(
        (p) => p.leftHandSide.offset == errorOffset,
      );
      if (matchingProp != null) {
        await builder.addDartFileEdit(file, (builder) {
          for (var i = 0; i < propUsages.length - 1; i++) {
            removeProp(usage, builder, propUsages[i]);
          }
        });
        return;
      }
    }
  }
}
