import 'package:over_react_analyzer_plugin/src/diagnostic/arrow_function_prop.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../test_util.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ArrowFunctionPropCascadeRuleTest);
  });
}

@reflectiveTest
class ArrowFunctionPropCascadeRuleTest extends OverReactAnalysisRuleTest {
  @override
  void setUp() {
    rule = ArrowFunctionPropCascadeRule();
    super.setUp();
  }

  test_arrowFunctionCascade() async {
    await assertDiagnostics(r'''
import 'package:over_react/over_react.dart';

dynamic someValue = 'hello';

var content = (Dom.button()
  ..onClick = (event) => someValue
  ..id = 'foo'
)();
''', [
      lint(118, 20),
    ]);
  }

  test_blockFunctionCascade_noDiagnostic() async {
    await assertNoDiagnostics(r'''
import 'package:over_react/over_react.dart';

var content = (Dom.button()
  ..onClick = (event) { }
  ..id = 'foo'
)();
''');
  }

  test_wrappedArrowFunctionCascade_noDiagnostic() async {
    await assertNoDiagnostics(r'''
import 'package:over_react/over_react.dart';

dynamic someValue = 'hello';

var content = (Dom.button()
  ..onClick = ((event) => someValue)
  ..id = 'foo'
)();
''');
  }
}
