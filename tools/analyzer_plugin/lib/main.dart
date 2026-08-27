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
import 'package:over_react_analyzer_plugin/src/fix/arrow_function_prop_fix.dart';
import 'package:over_react_analyzer_plugin/src/fix/callback_ref_fix.dart';
import 'package:over_react_analyzer_plugin/src/fix/consumed_props_return_value_fix.dart';
import 'package:over_react_analyzer_plugin/src/fix/create_ref_usage_fix.dart';
import 'package:over_react_analyzer_plugin/src/fix/duplicate_prop_cascade_fix.dart';
import 'package:over_react_analyzer_plugin/src/fix/forward_only_dom_props_fix.dart';
import 'package:over_react_analyzer_plugin/src/fix/incorrect_doc_comment_fix.dart';
import 'package:over_react_analyzer_plugin/src/fix/invalid_child_fix.dart';
import 'package:over_react_analyzer_plugin/src/fix/link_target_without_rel_fix.dart';
import 'package:over_react_analyzer_plugin/src/fix/missing_cascade_parens_fix.dart';
import 'package:over_react_analyzer_plugin/src/fix/missing_required_prop_fix.dart';
import 'package:over_react_analyzer_plugin/src/fix/non_defaulted_prop_fix.dart';
import 'package:over_react_analyzer_plugin/src/fix/proptypes_return_value_fix.dart';
import 'package:over_react_analyzer_plugin/src/fix/render_return_value_fix.dart';
import 'package:over_react_analyzer_plugin/src/fix/string_ref_fix.dart';
import 'package:over_react_analyzer_plugin/src/fix/style_value_fix.dart';
import 'package:over_react_analyzer_plugin/src/fix/style_value_property_fix.dart';
import 'package:over_react_analyzer_plugin/src/fix/unsafe_required_prop_access_fix.dart';
import 'package:over_react_analyzer_plugin/src/fix/iterator_key_fix.dart';
import 'package:over_react_analyzer_plugin/src/fix/variadic_children_fix.dart';
import 'package:over_react_analyzer_plugin/src/fix/variadic_children_with_keys_fix.dart';
import 'package:over_react_analyzer_plugin/src/assist/add_props.dart';
import 'package:over_react_analyzer_plugin/src/assist/convert_class_or_function_component.dart';
import 'package:over_react_analyzer_plugin/src/assist/extract_component.dart';
import 'package:over_react_analyzer_plugin/src/assist/refs/add_create_ref_assist.dart';
import 'package:over_react_analyzer_plugin/src/assist/toggle_stateful.dart';
import 'package:over_react_analyzer_plugin/src/assist/wrap_unwrap.dart';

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

    // Quick fixes
    registry.registerFixForRule(ArrowFunctionPropCascadeRule.code, ArrowFunctionPropCascadeFix.new);
    registry.registerFixForRule(CallbackRefRule.code, CallbackRefFix.new);
    registry.registerFixForRule(ConsumedPropsReturnValueRule.code, ConsumedPropsReturnValueFix.new);
    registry.registerFixForRule(CreateRefUsageRule.code, CreateRefUsageFix.new);
    registry.registerFixForRule(DuplicatePropCascadeRule.code, DuplicatePropCascadeFix.new);
    registry.registerFixForRule(ForwardOnlyDomPropsToDomBuildersRule.code, ForwardOnlyDomPropsFix.new);
    registry.registerFixForRule(IncorrectDocCommentLocationRule.code, IncorrectDocCommentFix.new);
    registry.registerFixForRule(InvalidChildRule.code, InvalidChildFix.new);
    registry.registerFixForRule(LinkTargetUsageWithoutRelRule.code, LinkTargetWithoutRelFix.new);
    registry.registerFixForRule(MissingCascadeParensRule.code, MissingCascadeParensFix.new);
    registry.registerFixForRule(MissingRequiredPropRule.lateRequiredCode, MissingRequiredPropFix.new);
    registry.registerFixForRule(MissingRequiredPropRule.annotationRequiredCode, MissingRequiredPropFix.new);
    registry.registerFixForRule(NonDefaultedPropRule.code, NonDefaultedPropFix.new);
    registry.registerFixForRule(PropTypesReturnValueRule.code, PropTypesReturnValueFix.new);
    registry.registerFixForRule(RenderReturnValueRule.invalidTypeErrorCode, RenderReturnValueAddInvocationFix.new);
    registry.registerFixForRule(RenderReturnValueRule.preferNullOverFalseErrorCode, RenderReturnValueFalseToNullFix.new);
    registry.registerFixForRule(StringRefRule.code, StringRefFix.new);
    registry.registerFixForRule(StyleValueRule.propertyCode, StyleValuePropertyFix.new);
    registry.registerFixForRule(StyleValueRule.code, StyleValueFix.new);
    registry.registerFixForRule(UnsafeRequiredPropAccessRule.code, UnsafeRequiredPropAccessFix.new);
    registry.registerFixForRule(VariadicChildrenRule.code, VariadicChildrenFix.new);
    registry.registerFixForRule(VariadicChildrenWithKeysRule.code, VariadicChildrenWithKeysFix.new);
    registry.registerFixForRule(IteratorKeyRule.code, IteratorKeyListLiteralFix.new);

    // Quick assists
    registry.registerAssist(AddPropsAssist.new);
    registry.registerAssist(AddUseOrCreateRefAssist.new);
    registry.registerAssist(ConvertToFunctionComponentAssist.new);
    registry.registerAssist(ConvertToClassComponentAssist.new);
    registry.registerAssist(ExtractComponentAssist.new);
    registry.registerAssist(ExtractStatefulComponentAssist.new);
    registry.registerAssist(MakeStatefulAssist.new);
    registry.registerAssist(MakeStatelessAssist.new);
    registry.registerAssist(WrapInElementAssist.new);
  }
}
