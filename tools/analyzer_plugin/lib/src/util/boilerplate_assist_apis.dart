import 'package:analyzer/dart/ast/ast.dart';
import 'package:collection/collection.dart' show IterableExtension;
import 'package:over_react_analyzer_plugin/src/over_react_builder_parsing.dart' as orbp;
import 'package:source_span/source_span.dart';

import '../util/util.dart';

/// A mixin that allows easy access to common APIs needed when writing assists
/// that manipulate component boilerplate.
///
/// Requires that [node] returns the current AST node at the cursor.
mixin ComponentDeclarationAssistApi {
  AstNode get node;

  late SourceFile componentSourceFile;

  orbp.ClassComponentDeclaration? componentDeclaration;

  late orbp.ErrorCollector errorCollector;

  bool? _isAValidComponentDeclaration;

  bool get isAValidComponentDeclaration {
    if (_isAValidComponentDeclaration == null) {
      throw StateError('API not initialized. Call `initializeAssistApi` before accessible API members.');
    }

    return _isAValidComponentDeclaration!;
  }

  String get normalizedComponentName => orbp.normalizeNameAndRemoveSuffix(componentDeclaration!.component);

  NamedType get componentSupertypeNode => componentDeclaration!.component.nodeHelper.superclass!;

  orbp.Union<orbp.BoilerplateProps, orbp.BoilerplatePropsMixin> get props => componentDeclaration!.props;

  orbp.Union<orbp.BoilerplateState, orbp.BoilerplateStateMixin>? get state => componentDeclaration!.state;

  bool _validateAndDetectBoilerplate() {
    final parent = node.tryCast<SimpleIdentifier>()?.parent;
    final classNode =
        (parent is ClassDeclaration ? parent : null) ?? node.tryCast<ClassDeclaration>();
    if (classNode == null) return false;

    final members = orbp.detectBoilerplateMembers(node.thisOrAncestorOfType<CompilationUnit>()!);
    final declarations = orbp.getBoilerplateDeclarations(members, errorCollector).toList();

    componentDeclaration = declarations.whereType<orbp.ClassComponentDeclaration>().firstWhereOrNull((c) {
      return c.component.node == classNode;
    });

    _isAValidComponentDeclaration =
        componentDeclaration != null && componentDeclaration!.version == orbp.Version.v4_mixinBased;
    return isAValidComponentDeclaration;
  }

  bool initializeAssistApi(String sourceFileContent) {
    componentSourceFile = SourceFile.fromString(sourceFileContent);
    errorCollector = orbp.ErrorCollector.print(componentSourceFile);
    return _validateAndDetectBoilerplate();
  }
}
