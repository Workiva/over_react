import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:over_react_analyzer_plugin/src/over_react_builder_parsing.dart' as orbp;
import 'package:over_react_analyzer_plugin/src/util/boilerplate_utils.dart';
import 'package:source_span/source_span.dart';

class BoilerplateValidatorRule extends MultiAnalysisRule {
  BoilerplateValidatorRule()
      : super(
          name: 'over_react_boilerplate_error',
          description: 'Something is malformed in your component boilerplate.',
        );

  static const errorCode = LintCode(
    'over_react_boilerplate_error',
    '{0}',
    severity: DiagnosticSeverity.ERROR,
  );

  static const warningCode = LintCode(
    'over_react_boilerplate_warning',
    '{0}',
    severity: DiagnosticSeverity.WARNING,
  );

  static const debugCode = LintCode(
    'over_react_boilerplate_debug',
    '{0}',
    severity: DiagnosticSeverity.INFO,
  );

  @override
  List<LintCode> get diagnosticCodes => [errorCode, warningCode, debugCode];

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    registry.addCompilationUnit(this, _BoilerplateValidatorVisitor(this, context));
  }
}

class _BoilerplateValidatorVisitor extends SimpleAstVisitor<void> {
  _BoilerplateValidatorVisitor(this.rule, this.context);

  final BoilerplateValidatorRule rule;
  final RuleContext context;

  static final _debugCommentPattern = RegExp(r'//\s*debug:.*\bover_react_boilerplate\b');

  @override
  void visitCompilationUnit(CompilationUnit unit) {
    final content = context.currentUnit!.content;
    final filePath = context.currentUnit!.file.path;

    final debugMatch = _debugCommentPattern.firstMatch(content);
    final debug = debugMatch != null;
    if (debug) {
      rule.reportAtOffset(
        debugMatch.start,
        debugMatch.end - debugMatch.start,
        diagnosticCode: BoilerplateValidatorRule.debugCode,
        arguments: ['Boilerplate debugging hints enabled'],
      );
    }

    final sourceFile = SourceFile.fromString(content, url: filePath);

    final errorCollector = orbp.ErrorCollector.callback(
      sourceFile,
      // ignore: avoid_types_on_closure_parameters
      onError: (message, [SourceSpan? span]) {
        if (span != null) {
          rule.reportAtOffset(
            span.start.offset,
            span.length,
            diagnosticCode: BoilerplateValidatorRule.errorCode,
            arguments: [message],
          );
        } else {
          rule.reportAtOffset(0, 0, diagnosticCode: BoilerplateValidatorRule.errorCode, arguments: [message]);
        }
      },
      // ignore: avoid_types_on_closure_parameters
      onWarning: (message, [SourceSpan? span]) {
        if (span != null) {
          rule.reportAtOffset(
            span.start.offset,
            span.length,
            diagnosticCode: BoilerplateValidatorRule.warningCode,
            arguments: [message],
          );
        } else {
          rule.reportAtOffset(0, 0, diagnosticCode: BoilerplateValidatorRule.warningCode, arguments: [message]);
        }
      },
    );

    final members = orbp.detectBoilerplateMembers(unit);
    for (final member in members.allMembers) {
      if (debug) {
        rule.reportAtToken(member.name, diagnosticCode: BoilerplateValidatorRule.debugCode, arguments: [member.debugString]);
      }

      if (member.versionConfidences.toList().every((vcp) => vcp.confidence <= orbp.Confidence.neutral)) continue;

      // Check part directive
      final overReactGeneratedPartDirective = getOverReactGeneratedPartDirective(unit);
      if (overReactGeneratedPartDirective == null) {
        rule.reportAtToken(
          member.name,
          diagnosticCode: BoilerplateValidatorRule.errorCode,
          arguments: ['A `.over_react.g.dart` part directive is required to use OverReact component boilerplate.'],
        );
      } else {
        final libraryElement = context.libraryElement;
        if (libraryElement != null) {
          final uri = libraryElement.firstFragment.source.uri;
          if (!overReactGeneratedPartDirectiveIsValid(overReactGeneratedPartDirective, uri)) {
            rule.reportAtToken(
              member.name,
              diagnosticCode: BoilerplateValidatorRule.errorCode,
              arguments: ['A valid `.over_react.g.dart` part directive is required to use OverReact component boilerplate.'],
            );
          }
        }
      }
    }

    final declarations = orbp.getBoilerplateDeclarations(members, errorCollector).toList();
    for (var j = 0; j < declarations.length; j++) {
      final declaration = declarations[j];
      declaration.validate(errorCollector);

      if (debug) {
        final declarationName =
            'Declaration ${j + 1}/${declarations.length} - ${declaration.runtimeType}, ${declaration.version.toString().split('.').last}';
        final declMembers = declaration.members.toList();
        for (var i = 0; i < declMembers.length; i++) {
          final member = declMembers[i];
          rule.reportAtToken(
            member.name,
            diagnosticCode: BoilerplateValidatorRule.debugCode,
            arguments: ['Member ${i + 1}/${declMembers.length} of $declarationName'],
          );
        }
      }
    }

    // Check for unnecessary part directive
    final overReactGeneratedPartDirective = getOverReactGeneratedPartDirective(unit);
    if (declarations.isEmpty && overReactGeneratedPartDirective != null) {
      rule.reportAtNode(
        overReactGeneratedPartDirective,
        diagnosticCode: BoilerplateValidatorRule.errorCode,
        arguments: [
          'This part will not be generated because there are no valid OverReact component boilerplate '
              'declarations in this file. If you expect this file to contain OverReact component boilerplate declarations, '
              'double check that they have no syntax errors / lints. Otherwise, the part can safely be removed.'
        ],
      );
    } else if (declarations.isNotEmpty && overReactGeneratedPartDirective != null) {
      final libraryElement = context.libraryElement;
      if (libraryElement != null) {
        final uri = libraryElement.firstFragment.source.uri;
        if (!overReactGeneratedPartDirectiveIsValid(overReactGeneratedPartDirective, uri)) {
          rule.reportAtNode(
            overReactGeneratedPartDirective,
            diagnosticCode: BoilerplateValidatorRule.errorCode,
            arguments: [
              'The generated part name must match the name of the file that contains it, but with `over_react.g.dart` for the file extension.'
            ],
          );
        }
      }
    }
  }
}

enum PartDirectiveErrorType { missing, invalid }

extension on SourceSpan {
  SourceRange asRange() => SourceRange(start.offset, length);
}

Iterable<PartDirective> getNonGeneratedParts(CompilationUnit libraryUnit) {
  return libraryUnit.directives.whereType<PartDirective>().where((part) {
    final stringValue = part.uri.stringValue;
    return stringValue == null || !stringValue.endsWith('.g.dart');
  });
}
