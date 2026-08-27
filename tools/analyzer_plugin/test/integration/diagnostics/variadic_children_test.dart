import 'package:over_react_analyzer_plugin/src/diagnostic/variadic_children.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../test_util.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(VariadicChildrenRuleTest);
  });
}

@reflectiveTest
class VariadicChildrenRuleTest extends OverReactAnalysisRuleTest {
  @override
  void setUp() {
    rule = VariadicChildrenRule();
    super.setUp();
  }

  test_listLiteralChildren() async {
    await assertDiagnostics(r'''
import 'package:over_react/over_react.dart';

var content = Dom.div()([
  Dom.span()(),
  Dom.span()(),
]);
''', [
      lint(70, 37),
    ]);
  }

  test_variadicChildren_noDiagnostic() async {
    await assertNoDiagnostics(r'''
import 'package:over_react/over_react.dart';

var content = Dom.div()(
  Dom.span()(),
  Dom.span()(),
);
''');
  }
}
