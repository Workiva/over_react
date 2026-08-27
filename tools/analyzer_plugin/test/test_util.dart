import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:over_react_analyzer_plugin/src/component_usage.dart';
import 'package:over_react_analyzer_plugin/src/util/ast_util.dart';

/// Parses [dartSource] and returns the unresolved AST, throwing if there are any syntax errors.
CompilationUnit parseAndGetUnit(String dartSource) {
  final result = parseString(
    content: dartSource,
    throwIfDiagnostics: false,
    path: 'dart source from string',
  );
  if (result.errors.isNotEmpty) {
    throw ArgumentError('Parse errors in source:\n${result.errors.join('\n')}');
  }
  return result.unit;
}

/// Parses [dartSource] and returns the first node of type [T].
T parseAndGetNode<T extends AstNode>(String dartSource) => allDescendantsOfType<T>(parseAndGetUnit(dartSource)).first;

/// Parses [dartSource] as an expression and returns the first component usage.
FluentComponentUsage parseAndGetComponentUsage(String dartSource) {
  final usage = getComponentUsage(parseAndGetNode<InvocationExpression>(dartSource));
  if (usage == null) throw ArgumentError('Source did not contain component usage');
  return usage;
}

/// Returns [expression] parsed as AST.
Future<Expression> parseExpression(
  String expression, {
  String imports = '',
  bool isResolved = false,
}) async {
  late CompilationUnit unit;
  final source = '''
    $imports
    void wrapperFunction() {
      (
        $expression
      );
    }
  ''';
  if (isResolved) {
    throw UnsupportedError('Resolved parsing is not yet supported in the new test infrastructure');
  } else {
    unit = parseString(content: source).unit;
  }
  final parsedFunction = unit.childEntities.whereType<FunctionDeclaration>().last;
  final body = parsedFunction.functionExpression.body as BlockFunctionBody;
  final statement = body.block.statements.single as ExpressionStatement;
  return (statement.expression as ParenthesizedExpression).expression;
}

/// Base class for analysis rule tests that need over_react types.
///
/// Provides a stub over_react package with minimal types needed for
/// most diagnostic tests.
abstract class OverReactAnalysisRuleTest extends AnalysisRuleTest {
  @override
  void setUp() {
    _addOverReactStubPackage();
    super.setUp();
  }

  void _addOverReactStubPackage() {
    newPackage('over_react')
      ..addFile('lib/over_react.dart', r'''
export 'src/component_declaration/component_base.dart';
export 'src/component_declaration/function_component.dart';
export 'src/component/dom_components.dart';
export 'src/component/ref_util.dart';
export 'src/component/hooks.dart';
export 'src/component/prop_mixins.dart';
export 'src/util/react_wrappers.dart';
export 'src/util/map_util.dart';
''')
      ..addFile('lib/src/component_declaration/component_base.dart', r'''
abstract class UiProps implements Map<dynamic, dynamic> {
  String? id;
  String? className;
  String? key;
  dynamic ref;
  dynamic style;
  dynamic children;
  dynamic onClick;
  dynamic onChange;
  String? href;
  String? target;
  String? rel;

  void addProps(Map? propMap) {}
  void modifyProps(dynamic modifier) {}
  void addUnconsumedProps(dynamic props, dynamic consumedProps) {}
  void addUnconsumedDomProps(dynamic props, dynamic consumedProps) {}

  dynamic call([c1, c2, c3, c4, c5, c6, c7, c8, c9, c10]) => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

abstract class UiComponent2<T extends UiProps> {
  T get props;
  dynamic get defaultProps => null;
  dynamic get propTypes => null;
  static dynamic getDerivedStateFromProps(dynamic nextProps, dynamic prevState) => null;
  dynamic render();
  T newProps();
  T newState();
  dynamic typedPropsFactory(dynamic input);
  dynamic typedPropsFactoryJs(dynamic input);
  dynamic typedStateFactory(dynamic input);
  dynamic typedStateFactoryJs(dynamic input);
  dynamic keyForProp(dynamic key);
  List<dynamic> get consumedProps;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

abstract class UiStatefulComponent2<T extends UiProps, S extends UiState> extends UiComponent2<T> {
  S get state;
}

abstract class UiState {}

class PropsMeta {
  dynamic forMixin(Type mixin) => null;
  dynamic forMixins(Set<Type> mixins) => null;
}

PropsMeta get propsMeta => PropsMeta();

typedef UiFactory<T extends UiProps> = T Function();

mixin DomPropsMixin on UiProps {}
mixin UbiquitousDomPropsMixin on UiProps {}
''')
      ..addFile('lib/src/component_declaration/function_component.dart', r'''
import 'component_base.dart';

UiFactory<T> uiFunction<T extends UiProps>(
  dynamic Function(T props) functionComponent, [
  dynamic config,
]) {
  throw UnimplementedError();
}
''')
      ..addFile('lib/src/component/dom_components.dart', r'''
import '../component_declaration/component_base.dart';

class Dom {
  static UiFactory<DomProps> get div => _factory;
  static UiFactory<DomProps> get span => _factory;
  static UiFactory<DomProps> get a => _factory;
  static UiFactory<DomProps> get button => _factory;
  static UiFactory<DomProps> get input => _factory;
  static UiFactory<DomProps> get img => _factory;
  static UiFactory<DomProps> get li => _factory;
  static UiFactory<DomProps> get ul => _factory;

  static UiFactory<DomProps> get _factory => throw UnimplementedError();
}

class DomProps extends UiProps {
  dynamic call([c1, c2, c3, c4, c5, c6, c7, c8, c9, c10]) => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
''')
      ..addFile('lib/src/component/ref_util.dart', r'''
class Ref<T> {
  T? current;
}

Ref<T> createRef<T>() => Ref<T>();
''')
      ..addFile('lib/src/component/hooks.dart', r'''
import 'ref_util.dart';

Ref<T> useRef<T>([T? initialValue]) => Ref<T>();
T useState<T>(T initialValue) => initialValue;
void useEffect(dynamic Function() create, [List<Object?>? dependencies]) {}
T useCallback<T extends Function>(T callback, List<Object?> dependencies) => callback;
T useMemo<T>(T Function() create, List<Object?> dependencies) => create();
void useReducer(dynamic reducer, dynamic initialState) {}
void useContext(dynamic context) {}
void useLayoutEffect(dynamic Function() create, [List<Object?>? dependencies]) {}
void useDebugValue(dynamic value) {}
void useImperativeHandle(dynamic ref, dynamic Function() create, [List<Object?>? dependencies]) {}
''')
      ..addFile('lib/src/component/prop_mixins.dart', r'''
import '../component_declaration/component_base.dart';

mixin ReactPropsMixin on UiProps {}
''')
      ..addFile('lib/src/util/react_wrappers.dart', r'''
dynamic getProps(dynamic component) => {};
''')
      ..addFile('lib/src/util/map_util.dart', r'''
dynamic getPropsToForward(dynamic props, {dynamic consumedProps}) => {};
''');
  }
}
