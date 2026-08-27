import 'package:over_react_analyzer_plugin/src/diagnostic/pseudo_static_lifecycle.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../test_util.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(PseudoStaticLifecycleRuleTest);
  });
}

@reflectiveTest
class PseudoStaticLifecycleRuleTest extends OverReactAnalysisRuleTest {
  @override
  void setUp() {
    rule = PseudoStaticLifecycleRule();
    super.setUp();
  }

  test_instanceMemberInDefaultProps() async {
    await assertDiagnostics(r'''
import 'package:over_react/over_react.dart';

class TestComponent extends UiComponent2<UiProps> {
  @override
  get defaultProps => (newProps()
    ..id = someInstanceMethod()
  );

  String someInstanceMethod() => 'test';

  @override
  render() => null;
}
''', [
      lint(131, 18),
    ]);
  }

  test_allowedMembersInDefaultProps_noDiagnostic() async {
    await assertNoDiagnostics(r'''
import 'package:over_react/over_react.dart';

class TestComponent extends UiComponent2<UiProps> {
  @override
  get defaultProps => (newProps()
    ..id = 'foo'
  );

  @override
  render() => null;
}
''');
  }
}
