import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:over_react_analyzer_plugin/src/over_react_builder_parsing.dart' as orbp;

class IncorrectDocCommentFix extends ResolvedCorrectionProducer {
  static const _fixKind = FixKind(
    'over_react.fix.moveDocCommentAboveFactory',
    200,
    'Move comment above factory',
  );

  IncorrectDocCommentFix({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => _fixKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final docComment = coveringNode;
    if (docComment is! Comment) return;

    final declarations = orbp.parseDeclarations(unit, null);
    for (final decl in declarations) {
      if (decl is orbp.PropsMapViewOrFunctionComponentDeclaration) continue;

      final factories = decl.members.whereType<orbp.BoilerplateFactory>();
      if (factories.isEmpty) continue;

      final factory = factories.first.node;
      if (factory.documentationComment != null) continue;

      for (final member in decl.members) {
        final memberDocComment = member.node.documentationComment;
        if (memberDocComment != null && memberDocComment.offset == docComment.offset) {
          final content = unitResult.content;
          var end = docComment.end;
          if (end < content.length && content[end] == '\n') {
            end = end + 1;
          }

          await builder.addDartFileEdit(file, (builder) {
            builder.addDeletion(SourceRange(docComment.offset, end - docComment.offset));
            builder.addInsertion(factory.offset, (builder) {
              for (final line in docComment.childEntities) {
                builder.write('$line\n');
              }
            });
          });
          return;
        }
      }
    }
  }
}
