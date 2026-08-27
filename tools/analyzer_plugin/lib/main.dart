import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';

import 'package:over_react_analyzer_plugin/src/diagnostic/arrow_function_prop.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/bad_key.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/boilerplate_validator.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/callback_ref.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/consumed_props_return_value.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/create_ref_usage.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/dom_prop_types.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/duplicate_prop_cascade.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/exhaustive_deps.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/forward_only_dom_props_to_dom_builders.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/incorrect_doc_comment_location.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/invalid_child.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/iterator_key.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/link_target_without_rel.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/missing_cascade_parens.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/missing_required_prop.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/non_defaulted_prop.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/proptypes_return_value.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/pseudo_static_lifecycle.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/render_return_value.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/rules_of_hooks.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/string_ref.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/style_value_diagnostic.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/unsafe_required_prop_access.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/variadic_children.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/variadic_children_with_keys.dart';

final plugin = OverReactPlugin();

class OverReactPlugin extends Plugin {
  @override
  String get name => 'over_react';

  @override
  void register(PluginRegistry registry) {
    // Warning rules (enabled by default)
    registry.registerWarningRule(PropTypesReturnValueRule());
    registry.registerWarningRule(DuplicatePropCascadeRule());
    registry.registerWarningRule(LinkTargetUsageWithoutRelRule());
    registry.registerWarningRule(BadKeyRule());
    registry.registerWarningRule(VariadicChildrenRule());
    registry.registerWarningRule(ArrowFunctionPropCascadeRule());
    registry.registerWarningRule(RenderReturnValueRule());
    registry.registerWarningRule(InvalidChildRule());
    registry.registerWarningRule(StringRefRule());
    registry.registerWarningRule(CallbackRefRule());
    registry.registerWarningRule(MissingCascadeParensRule());
    registry.registerWarningRule(MissingRequiredPropRule());
    registry.registerWarningRule(PseudoStaticLifecycleRule());
    registry.registerWarningRule(InvalidDomAttributeRule());
    registry.registerWarningRule(StyleValueRule());
    registry.registerWarningRule(BoilerplateValidatorRule());
    registry.registerWarningRule(VariadicChildrenWithKeysRule());
    registry.registerWarningRule(IncorrectDocCommentLocationRule());
    registry.registerWarningRule(ConsumedPropsReturnValueRule());
    registry.registerWarningRule(ForwardOnlyDomPropsToDomBuildersRule());
    registry.registerWarningRule(IteratorKeyRule());
    registry.registerWarningRule(RulesOfHooksRule());
    registry.registerWarningRule(ExhaustiveDepsRule());
    registry.registerWarningRule(NonDefaultedPropRule());
    registry.registerWarningRule(CreateRefUsageRule());
    registry.registerWarningRule(UnsafeRequiredPropAccessRule());
  }
}
