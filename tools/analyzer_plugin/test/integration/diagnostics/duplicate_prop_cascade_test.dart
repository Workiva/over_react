import 'package:over_react_analyzer_plugin/src/diagnostic/duplicate_prop_cascade.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../test_util.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(DuplicatePropCascadeRuleTest);
  });
}

@reflectiveTest
class DuplicatePropCascadeRuleTest extends OverReactAnalysisRuleTest {
  @override
  void setUp() {
    rule = DuplicatePropCascadeRule();
    super.setUp();
  }

  test_duplicateProp() async {
    await assertDiagnostics(r'''
import 'package:over_react/over_react.dart';

var content = (Dom.div()
  ..id = 'foo'
  ..id = 'bar'
)();
''', [
      lint(74, 2),
      lint(89, 2),
    ]);
  }

  test_noDuplicate() async {
    await assertNoDiagnostics(r'''
import 'package:over_react/over_react.dart';

var content = (Dom.div()
  ..id = 'foo'
  ..className = 'bar'
)();
''');
  }
}
