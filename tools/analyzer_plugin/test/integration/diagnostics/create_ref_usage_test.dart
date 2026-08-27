import 'package:over_react_analyzer_plugin/src/diagnostic/create_ref_usage.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../test_util.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(CreateRefUsageRuleTest);
  });
}

@reflectiveTest
class CreateRefUsageRuleTest extends OverReactAnalysisRuleTest {
  @override
  void setUp() {
    rule = CreateRefUsageRule();
    super.setUp();
  }

  test_createRefInFunctionComponent() async {
    await assertDiagnostics(r'''
import 'package:over_react/over_react.dart';

final Foo = uiFunction<UiProps>((props) {
  final ref = createRef();
  return (Dom.div()..ref = ref)();
}, null);
''', [
      lint(103, 9),
    ]);
  }

  test_useRefInFunctionComponent_noDiagnostic() async {
    await assertNoDiagnostics(r'''
import 'package:over_react/over_react.dart';

final Foo = uiFunction<UiProps>((props) {
  final ref = useRef();
  return (Dom.div()..ref = ref)();
}, null);
''');
  }
}
