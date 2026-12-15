# OverReact Changelog

## 5.10.0
- Update Dart SDK constraint to `^3.13.0`
- Analyzer plugin: upgrade to `analyzer: ^14.7.0` (latest), supporting projects with newer Dart language versions
    - Note: since legacy analyzer plugins have an isolated dependency tree, this can be used in any project regardless of its resolved `analyzer` version. 

## 5.9.0
- [#1022] Improve dart2js compile times and output size for apps with many components
  - Generated props and state implementations for mixin-based boilerplate now extend the new `GeneratedUiProps`/`GeneratedUiState` base classes, which own the backing map, instead of each declaring its own `props`/`state` field. In a large app, this cut dart2js global type inference from ~985s to ~280s and reduced output size by 55KB.
    - `GeneratedUiProps` and `GeneratedUiState` are for use by generated code only.
    - Legacy boilerplate is unchanged.
  - Avoid a dynamic `props` access in `react_wrappers` internals, which was responsible for about a third of global type inference time in a large app.

## 5.8.0
- Update analyzer dependency to `>=10.0.0 <15.0.0` (allow 11, 12, 13, and 14)
- Drop Dart 2 support; minimum SDK is now 3.0.0
- Fix Dart language level 3.0 errors and downstream compile errors by switching internal classes to `mixin` declarations
  - `GeneratedClass` - switched to `mixin`
  - `PropsMapViewMixin`, `StateMapViewMixin`, `MapViewMixin` - switched to `mixin`, also moved `implements` to `on`
  - Hand-authored mixin "generated" classes: 
    - Core: `$AriaPropsMixin`, `$ConnectFluxPropsMixin`, `$CssClassPropsMixin`, `$DomPropsMixin`, `$ReactPropsMixin`, `$SvgPropsMixin`, `$UbiquitousDomPropsMixin`
    - Components: `$ErrorBoundaryPropsMixin`, `$ErrorBoundaryStateMixin`, `$ResizeSensorPropsMixin`, `$TransitionPropsMixin`
  - While some of these are technically a breaking changes, there's very little chance of them impacting consumers, so we're releasing it as a minor.
  
    These classes have no known usages outside of over_react or its generated code, and are for internal use only. 
  
    Additionally, the `*MapViewMixin` ones never should have been exported in the first place, and have been deprecated accordingly.
  
## 5.7.0
- Remove `dart:mirrors` usage in builder to fix AOT compilation used in newer build_runner versions
- Remove `dart_style` and `pub_semver` dependencies, remove generated code formatter step
    - Generated code was already pretty well-formatted before it was passed to `dart_style`, and since consumers don't interact with generated code much, this should have very little impact.

## 5.6.2
- Analyzer plugin
  - Fix startup error (AOT compilation) in Dart 3
  - Allow analyzer 6.x, allowing parsing language versions <=3.7  

## 5.6.1
- Allow w_common 4 #1004 https://github.com/Workiva/over_react/pull/1004

## 5.6.0
- Update analyzer dependency to `>=5.13.0 <11.0.0` (allow 8, 9, and 10)
- Remove dependency on `transformer_utils`

## 5.5.0
- [#989] Optimize generated code to decrease dart2js compile size, saving ~577 bytes per component (when using `-03 --csp --minify`)
- [#992] Fix compilation errors for legacy boilerplate defined in libraries with a Dart language version of >=3.0
- [#993] Allow `@convertJsMapProp` props to be typed as `Map<dynamic, dynamic>?`, not just `Map?`

## 5.4.6
- [#986] Set up gha-dart-oss
- [#985] Remove entrypoint imports
- [#984] Rollout React 18 to tests and example apps

## 5.4.5
- Update analyzer dependency to `>=5.13.0 <8.0.0` (allow v8)
- Update dart_style dependency to `>=2.0.0 <4.0.0` (allow v3)
- Pub package tarball: exclude documentation image files, optimizing download size from ~5.9MB to ~1.3MB
- Consume react-dart 7.3.0 (React 18 compatible)

## 5.4.4
- [#972] Generate parts even when there are analysis warnings/errors in the source file's unresolved AST 
    - For example, the new `doc_directive_unknown` warning on doc comments in Dart 3

## 5.4.3
- [#966] Revert #964 (an attempt to fix `manageAndReturnTypedDisposable` typing)
- [#969] Use a `dart_dependency_validator.yaml` config file
- [#973] React 18 Prep
  - Bumps the minimum Dart SDK from `2.17.0` to `2.19.0`
- [#974] Fix fragment type check assert

## 5.4.2
- [#964] Fix bad override of `manageAndReturnTypedDisposable` caused by w_common 3.3.0

## 5.4.1
- [#958] Officially support Dart 3, raise SDK constraint explicitly
    - This did not involve any changes that would affect consumers; previous null-safe versions should also work in Dart 3.
    - Note: there's a known bug in Dart >=3.3.0 <3.5.0 that breaks behavior in DDC of certain functions passed to components, 
      such as refs and potentially JS callback props: https://github.com/dart-lang/sdk/issues/56897. 
    
      During development, we recommend either avoiding those Dart versions or compiling with dart2js.

- [#960] Raise `analyzer` upper bound to allow 6.x
- [#957] Docs: add more details around connect vs hooks

## 5.4.0
- [#941] Add Dart wrapper for React [lazy](https://react.dev/reference/react/lazy)
- [#952] Docs: fix diagram formatting in null safety migration guide

## 5.3.3
- [#951] Internal CI fixes

## 5.3.2
- [#948] Fix late required prop linting not working in non-null-safe libraries
- [#949] Add docs around migrating connect and wrapper components, improve helpfulness of required prop lints and runtime errors

## 5.3.1
- [#944] Analyzer plugin: Don't lint for required props that are specified due to prop forwarding

## 5.3.0
- [#937] Use and export a new, [more expressive typedef for `Object?` called `ReactNode`](https://github.com/Workiva/react-dart/pull/384)

## 5.2.1
- [#934] Tighten dependency ranges following null-safety release
- [#935] Docs: update null safety migration guide with required props codemod instructions

## 5.2.0
- [#920] Support conversion of prop values via annotations: `@ConvertProp`, `@convertJsMapProp`, `@convertJsRefProp`
- [#925] Remove publish action that always fails due to dry run warnings
- [#928] Fix num keys incorrectly linting as not unique
- [#930] Fix Analyzer Plugin error when typing keys
- [#932] Update the null safety migration documentation

## 5.1.1 & 5.1.2
- Fixes to CI [#921] [#922]
- Add auto-publish to pub.dev

## 5.1.0
- [#910] / [#916] Add null safety migration / component authoring guides.
- [#909] Deprecate the optional `initialValue` argument in the `useRef` hook. 
  - Use the `useRefInit` hook instead if you need to set an initial value. 
- [#909] Deprecate the optional `defaultValue` argument in `createContext`. 
  - Use `createContextInit` instead if you need to set a default value.
- [#917] Only validate required props in null-safe components 

## 5.0.1
- Consume over_react_test 3.0.0

## 5.0.0
- Migrate to null safety
- Support generating code for null-safe libraries _(while retaining support for non-null-safe libraries)_
- Add ability to declare required, optionally-non-nullable props and state fields using Dart's `late` keyword (AKA "late required props")
  - _Stay tuned for fully baked null safety documentation for this library!_

#### Analyzer plugin
- Add new lint, `over_react_required_prop` ([#896](https://github.com/Workiva/over_react/pull/896))
  - Warns for missing `late` required props
  - Supports linting for missing `@requiredProp` required props (these are deprecated in favor of `late`), but this is disabled by default
- Add new lint, `over_react_unsafe_required_prop_access`, that warns when accessing required props on potentially incomplete maps
- Reinstate functionality that had to be disabled in over_react 4.8.3 since it wasn't fully null-safe
  - Lints (AKA diagnostics)
    - `over_react_boilerplate_error`, `over_react_boilerplate_warning`
    - `over_react_incorrect_doc_comment_location`
  - Assist for toggling class component statefulness
- Update diagnostics, fixes, and assists to work on null-safe code, add null-safe test cases

### API additions
- Add members to UiProps to support `late` required props _(stay tuned for more documentation on these)_
  - Extension methods: getPropKey, containsProp, getRequiredProp(OrNull)
  - disableRequiredPropValidation
  - Internal use only: validateRequiredProps, requiredPropNamesToSkipValidation
- Add createContextInit for creating contexts with non-nullable values
- Add isLate field to PropDescriptor and StateDescriptor

### Breaking changes
- Deprecated API removals:
  - BuiltReduxUiComponent, BuiltReduxUiProps
  - `package:over_react/experimental.dart` (only exported built_redux APIs)
  - forwardRef _(not to be confused with `uiForwardRef`)_
  - The `displayName` argument of registerComponent and registerComponent2
- The following props classes can no longer be extended or instantiated directly (like most components). To instantiate them, use the factory instead.
    - FragmentProps
    - StrictModeProps
    - ReduxProviderProps (for extension, mix in ReduxProviderPropsMixin instead)
    - ProviderProps (factory: `Context.Provider`)
    - ConsumerProps (factory: `Context.Consumer`)
- The following props are now required:
    - `FluxUiPropsMixin.actions`, `FluxUiPropsMixin.store`
    - `ProviderProps.value` (`ProviderProps` is the return type of `Context.Provider`)
    - `ReduxMultiProviderProps.storesByContext`
    - `ReduxProviderProps.store`
- UiPropsMapView (deprecated) 
    - is now abstract and requires subclasses to override `selfFactory`
    - now extends directly from UiProps, and longer implements `MapView` (it still implements `Map`)
    - `props` now returns the backing map instead of `this`
- `react_dom.render` arg loosened from `ReactElement` to `dynamic`
- Other changes that we don't expect to affect consumers:
  - `PropsMeta`/`StateMeta` constructor arguments `fields` and `keys` are now required
  - `ProviderProps.props` type has been widened from `JsMap` to `Map` (now matches `ConsumerProps` and other props classes)
  - `ConnectPropsMixin` now `implements UiProps` (the one exported from `package:over_react/over_react.dart`) instead of `UiProps`'s superclass of the same name, `component_base.UiProps`.

## [4.11.1](https://github.com/Workiva/over_react/compare/4.11.0...4.11.1)
- [#881] Fix disableRequiredPropValidation annotation and add test

## [4.11.0](https://github.com/Workiva/over_react/compare/4.10.4...4.11.0)
- [#879] Backpatch @Props(disableRequiredPropValidation) annotation arg

## [4.10.4](https://github.com/Workiva/over_react/compare/4.10.3...4.10.4)
- [#853] Allow react 7 and w_flux 3

## [4.10.3](https://github.com/Workiva/over_react/compare/4.10.2...4.10.3)
- [#846] Update internals to prepare for react-dart 7.0.0

## [4.10.2](https://github.com/Workiva/over_react/compare/4.10.0...4.10.2)
- [#835] Upgrade dependencies, notably jumping to analyzer 5.x
     - analyzer: `^5.1.0` (was `>=1.7.2 <3.0.0`)
     - dart_style: `^2.0.0` (was `>=1.2.5 <3.0.0`)
     - w_common: `^3.0.0` (was `>=2.0.0 <4.0.0`)

## [4.10.0](https://github.com/Workiva/over_react/compare/4.9.1...4.10.0)
- [#829] Add improved prop forwarding methods (`UiProps.getPropsToForward`/`.addPropsToForward`)
- [#809], [#826], [#827] Example app dependency updates


## [4.9.1](https://github.com/Workiva/over_react/compare/4.9.0...4.9.1)
- [#824] Update 3rd party dependencies

## [4.9.0](https://github.com/Workiva/over_react/compare/4.8.5...4.9.0)
- [#820] Add Suspense Component
- [#819] More dependency updates

## [4.8.5](https://github.com/Workiva/over_react/compare/4.8.4...4.8.5)
- [#815] Dependency updates: `dart_dev: '>=3.0.0 <5.0.0'`
- [#816] Dependency updates: `w_common: '>=2.0.0 <4.0.0'`

## [4.8.4](https://github.com/Workiva/over_react/compare/4.8.3...4.8.4)
- 4.8.3 was missing the analyzer plugin in the published package for some reason, and this release should hopefully include it again.

## [4.8.3](https://github.com/Workiva/over_react/compare/4.8.2...4.8.3)
- [#807] Allow analyzer 2.x, fix analyzer plugin not starting in newer SDKs

## [4.8.2](https://github.com/Workiva/over_react/compare/4.8.1...4.8.2)
- [#804] Dependencies: raise analyzer to ^1.7.2, unpin meta
- [#805] Internal CI and dev_dependencies updates

## [4.8.1](https://github.com/Workiva/over_react/compare/4.8.0...4.8.1)
- [#802] Raise platform_detect upperbound to allow 2.x
- [#800] (Docs) Add Redux DevTools integration documentation

## [4.8.0](https://github.com/Workiva/over_react/compare/4.7.0...4.8.0)
- [#797] Add `overReactReduxDevToolsMiddlewareFactory` for constructing middleware with a `name`, allowing store instances to be separated in the Redux Dev Tools

## [4.7.0](https://github.com/Workiva/over_react/compare/4.6.0...4.7.0)
- [#795] Add `jsifyMapListProp` and `unjsifyMapListProp` conversion utils

## [4.6.0](https://github.com/Workiva/over_react/compare/4.5.0...4.6.0)
#### Analyzer Plugin
- [#788] Add new `over_react_hooks_exhaustive_deps` diagnostic that validates the dependency lists of React hooks such as `useEffect`, `useMemo`, and `useCallback`.

  Ported/forked from the JS eslint-plugin-react-hooks `react-hooks/exhaustive-deps` rule
([info from the React docs](https://reactjs.org/docs/hooks-effect.html#:~:text=If%20you%20use%20this%20optimization%2C%20make%20sure%20the%20array%20includes),
 [package](https://www.npmjs.com/package/eslint-plugin-react-hooks),
 [source](https://github.com/facebook/react/blob/main@%7B2020-10-16%7D/packages/eslint-plugin-react-hooks/src/ExhaustiveDeps.js)),
this Dart diagnostic aims to provide parity with the dev experience of the JS lint rule, with some tweaks to work better with Dart and over_react's flavor of React APIs.

## [4.5.0](https://github.com/Workiva/over_react/compare/4.4.4...4.5.0)
- [#785] Add utilities for jsifying/unsifying context props

## [4.4.4](https://github.com/Workiva/over_react/compare/4.4.3...4.4.4)
- [#782] w_common v2 rollout (part 1)
- [#783] w_common v2 rollout (part 2)

## [4.4.3](https://github.com/Workiva/over_react/compare/4.4.2...4.4.3)
- [#774] Make error message when component failed to initialize more helpful
- [#778] Allow w_common 2

## [4.4.2](https://github.com/Workiva/over_react/compare/4.4.1...4.4.2)
- [#770] Fix component names not showing in Error Boundary stacks for class-based components
- [#769] Add [documentation for wrapping JS components](https://github.com/Workiva/over_react/blob/master/doc/wrapping_js_components.md) using `uiJsComponent`

## [4.4.1](https://github.com/Workiva/over_react/compare/4.4.0...4.4.1)
- [#764] (Example app) Widen uuid dependency

## [4.4.0](https://github.com/Workiva/over_react/compare/4.3.1...4.4.0)

- [#743] Add `js_component.dart` entrypoint with utilities for wrapping JS React components. More in-depth documentation around how to use these APIs and best practices is coming soon.

#### Analyzer Plugin

- Fix diagnostics not working in Dart >=2.13, by upgrading to analyzer_plugin 0.6.0
- Diagnostics can be configured with custom severity, including disabling them ([docs](https://github.com/Workiva/over_react/blob/master/tools/analyzer_plugin/README.md#configuration))
- New diagnostics:
    - `over_react_create_ref_usage` - Warns when using createRef in a function component instead of useRef
    - `over_react_non_defaulted_prop` - Warns when using a prop in a function component instead of a local variable that defaults the prop
    - `over_react_rules_of_hooks` - Warns when calling hooks conditionally or using hooks outside of function components or custom hook functions
    - `over_react_style_camel_case` - Warns when using non-camelCased keys in `style` maps, which get ignored by React
- New assists:
  - Convert between function and class component syntax (only moves code around and doesn't migrate lifecycle methods, state, hooks, etc.)
- Improvements to existing features:
    - `over_react_invalid_render_return_type` - Update to work with function components
    - `over_react_duplicate_prop_cascade` - Fix duplicate DOM props not linting in certain cases
    - "Add ref" assist and ref object quick fixes - Update to work with function components
- Migrate most code to null safety, fix several potential null errors
- Improve test coverage

## [4.3.1](https://github.com/Workiva/over_react/compare/4.3.0...4.3.1)

- [#736] Raise dependency upper bounds to allow analyzer 1.x, built_redux 8.x, dart_style 2.x, and quiver 3.x

## [4.3.0](https://github.com/Workiva/over_react/compare/4.2.9...4.3.0)

- [#742] Update AriaPropsMixin
- [#737] Temporarily disable the mockito builder for better build perf
- [#741] Replace deprecated commands with new dart commands

## [4.2.9](https://github.com/Workiva/over_react/compare/4.2.8...4.2.9)

- [#733] Update SafeRenderManager to not be retained by the React tree it renders, to aid in memory leak testing. Outside of that context, this change has negligible effects.

## [4.2.8](https://github.com/Workiva/over_react/compare/4.2.7...4.2.8)

- [#729] Raise built_value lower bound to `^8.0.0`

## [4.2.7](https://github.com/Workiva/over_react/compare/4.2.7...4.2.6)

- [#730] Fix bug where components using the React Redux `useSelector` and `createSelectorHook` hook APIs would rerender on every store update, even when there were no changes to selected values

## [4.2.6](https://github.com/Workiva/over_react/compare/4.2.5...4.2.6)

- [#722] Dependency upgrades

## [4.2.5](https://github.com/Workiva/over_react/compare/4.2.4...4.2.5)
- [#720] Auto-tear-down ConnectFluxAdapterStores when backing Flux stores dispose
- Bump react lower bound to 6.1.4

Internal Tech Debt:
- Dev dependencies: remove dart2_constant, update test_html_builder and dependency_validator to latest
- CI: Don't run main build in Dart 2.14 until we can upgrade pkg:analyzer and get it passing again
- CI: Fix analyzer plugin build

## [4.2.4](https://github.com/Workiva/over_react/compare/4.2.3...4.2.4)
- [#710] Support type-checking directly from the `UiFactory` to better support JS components

## [4.2.3](https://github.com/Workiva/over_react/compare/4.2.2...4.2.3)
- [#708] Add 2.13.4 to CI matrix
- [#709] Raise the Dart SDK minimum to at least 2.11.0

## [4.2.2](https://github.com/Workiva/over_react/compare/4.2.1...4.2.2)

- Reinstate null-aware isDisposedOrDisposing (removed in [#703]/4.2.1) to support tests with mocked stores

## [4.2.1](https://github.com/Workiva/over_react/compare/4.2.0...4.2.1)

- [#703] Improve FluxUiComponent logging when attempting to subscribe to a disposed store

## [4.2.0](https://github.com/Workiva/over_react/compare/4.1.3...4.2.0)

- [#701] Add `elementType` convenience getter to `UiFactory`, Change `meta` dependency lower-bound to `1.1.6` to prevent dependency gridlock (missed in [#695]).

## [4.1.3](https://github.com/Workiva/over_react/compare/4.1.2...4.1.3)

- [#698] Conditionally unconvert style and children props

## [4.1.2](https://github.com/Workiva/over_react/compare/4.1.1...4.1.2)

- [#689] Copy language version comments to generated part files
- [#695] Widen Dependency Ranges Blocking Dart 2.13

## [4.1.1](https://github.com/Workiva/over_react/compare/4.1.0...4.1.1)

- [#685] Remove deprecated authors field from pubspec.yaml
- [#691] Enable resolution of build_web_compilers 2.12.0, fix Dart stable build

## [4.1.0](https://github.com/Workiva/over_react/compare/4.0.0...4.1.0)

- [#679] Update boilerplate to be compatible with Dart >=2.9.0.

  This introduced a new component factory syntax that future proofs the boilerplate syntax through Dart 2.12! For more information and migration instructions, refer to the [PR description](https://github.com/Workiva/over_react/pull/679).

- [#674] Add Redux hooks.

  Introducing new Redux hook APIs! OverReact consumers also using OverReact Redux can now use the `useDispatch`, `useSelector`, and `useStore` hooks. For more information, refer to the [documenation](https://github.com/Workiva/over_react/blob/master/doc/over_react_redux_documentation.md#hooks).

- [#655] Add the capability to configure `ComponentTypeMeta` on functional components via `setComponentMeta`.

  Those who used class based components were accustomed to being able to modify meta data by using the `@Component2()` annotation. Previously, there was no way to do this on functional components. However, the new `setComponentMeta` API fixes this and allows for similar capabilities on functional components.

## 4.0.0

This stable, __major__ release of over_react includes:

### ReactJS 17.x Support

The underlying `.js` files provided by this package are now ReactJS version `17.0.1`.

> __[Full List of Breaking Changes](https://github.com/Workiva/over_react/pull/647)__

## [3.12.1](https://github.com/Workiva/over_react/compare/3.12.0...3.12.1)
- [#643] Use `propsOrStateMapsEqual` in `memo` so that function tearoffs don't cause unnecessary rerenders.

## [3.12.0](https://github.com/Workiva/over_react/compare/3.11.0...3.12.0)
- [#641] Expose new event helper APIs. In react-dart, using the `SyntheticEvent` class constructors were deprecated.
New event helpers were added as a replacement, and to make their usage convenient, these helpers have been exposed directly via OverReact.

## [3.11.0](https://github.com/Workiva/over_react/compare/3.10.1...3.11.0)

- [#633] Add `staticMeta`, `addUnconsumedProps`, and `addUnconsumedDomProps` to the `UiProps` component base class to allow
for deriving consumed props in function components. See the [Props Mixin Component Composition Doc](./doc/props_mixin_component_composition.md) for examples.
- [#635] Bump `react` minimum version to 5.6.1 to pull in the [Chrome 86 DDC workaround](https://github.com/cleandart/react-dart/pull/280)

## [3.10.1](https://github.com/Workiva/over_react/compare/3.10.0...3.10.1)

- [#500] Improve error messages for boilerplate-related issues
    - This notably includes major improvements to build/analyzer errors for function components

## [3.10.0](https://github.com/Workiva/over_react/compare/3.9.0...3.10.0)
- [#621] Add WithTransition wrapper component to enable "controlled" transitions using props
* [#628] Fix Redux dev tools middleware console logging when `hierarchicalLoggingEnabled` is false

## [3.9.0](https://github.com/Workiva/over_react/compare/3.8.1...3.9.0)

- [#620] Fix issue where `uiForwardRef`/`memo` components were being passed JSified props (by consuming [react-dart's `forwardRef2`/`memo2`](https://github.com/cleandart/react-dart/pull/275))
- [#618] Add `makeMapStateToProps`/etc. arguments to `connect` to enable creation of closures specific to component instances
- [#625] Address analyzer lints / hints

## [3.8.1](https://github.com/Workiva/over_react/compare/3.8.0...3.8.1)

__Bug Fixes__
  - [#623] Include deprecation annotations on legacy props mixins

__Other Changes__
  - [#487] Readme Improvements
  - [#619] Redux example app: Replace deprecated ExpansionPanel with new Accordion from MaterialUi

## [3.8.0](https://github.com/Workiva/over_react/compare/3.7.0...3.8.0)

__New Features__

- 🎉 🎉 🎉 __Support for function components, memo and hooks!!!__ 🎉 🎉 🎉

    Sooooo much work from so many amazing people made this possible, but to summarize:

    - [#606] Add support for function components
    - [#613] Add support for `memo` higher order component
    - [#611] Hooks, hooks, and more hooks!
        - useState
        - useCallback
        - useContext
        - useEffect
        - useLayoutEffect
        - useReducer
        - useRef
        - useMemo
        - useImperativeHandle
        - useDebugValue

    <p><br>It works like this...</p>

    Define the component
    ```dart
    mixin FancyBorderProps on UiProps {
      String color;
    }

    UiFactory<FancyBorderProps> FancyBorder = uiFunction(
      (props) {
        // props is typed as a `FancyBorderProps`
        // whatever you return here will be rendered
        return (Dom.div()..className = 'fancy-border border-${props.color}')(
          props.children,
        );
      },
      $FancyBorderConfig, // ignore: undefined_identifier
    );
    ```

    Render the component _(exact same consumer API as a class-based component)_:
    ```dart
    import 'package:over_react/over_react.dart';
    import 'fancy_border.dart'; // Where your component is defined

    main() {
      final renderedWidget = (FancyBorder()..color = /* some color value */)(
        // put some children here!
      );

      react_dom.render(renderedWidget, querySelector('#idOfSomeNodeInTheDom'));
    }
    ```

__Other Changes__

- [#612] Deprecate `forwardRef` / add `uiForwardRef` as its replacement


## [3.7.0](https://github.com/Workiva/over_react/compare/3.6.0...3.7.0)

__Library Changes:__
- [#499] Add PureComponentMixin
    - Allows you to build components similar to [React.PureComponent](https://reactjs.org/docs/react-api.html#reactpurecomponent)!
- [#462], [#608] Redux connect performance optimizations
- [#501] Add code snippet for Redux connected components

__Analyzer Plugin Changes:__
- [#603] Add tests for _"toggle stateful"_ assist
- [#604] Restore analyzer plugin Git history

## [3.6.0](https://github.com/Workiva/over_react/compare/3.5.3...3.6.0)

- Add [OverReact Analyzer Plugin (beta)](https://github.com/Workiva/over_react/tree/master/tools/analyzer_plugin) ⚡️
    > A Dart analyzer plugin for OverReact, bringing analysis-time checks and behavior to IDEs using the Dart Analysis Server (including JetBrains IDEs and VS Code).
    >
    > Functionality includes checking for issues that cause React warnings/errors at runtime, linting for best practices, adding "assists" for common edits to component syntax and boilerplate, and more!

- [#498] Fix missing `allowInterop` call in `OverReactReduxDevToolsMiddleware.handleEventFromRemote`
- Documentation updates
    - [#489] Docs: Update `FluxUiPropsMixin` example
    - [#492] Docs: Note that props can only be declared in mixins

## [3.5.3](https://github.com/Workiva/over_react/compare/3.5.2...3.5.3)
- [#496] Emit a build error for mismatched components in the new boilerplate

## [3.5.2](https://github.com/Workiva/over_react/compare/3.5.1...3.5.2)
- [#494] Widen analyzer range to include 0.39.x

## [3.5.1](https://github.com/Workiva/over_react/compare/3.5.0...3.5.1)
- [#488] Add missing _ to factory assignment in boilerplate snippets
- [#490] Allow static members in concrete props/state classes in new, mixin-based boilerplate

## [3.5.0](https://github.com/Workiva/over_react/compare/3.4.1...3.5.0)
- Introduce new and improved component boilerplate syntax 🎉

    ![side-by-side comparison of old and new boilerplate for a simple component](doc/new-boilerplate-side-by-side.png)

    See our [migration guide](https://github.com/Workiva/over_react/blob/master/doc/new_boilerplate_migration.md) for more information around these changes, including why we made them and how to convert existing components to use thew new syntax.

    The existing boilerplate syntax will be deprecated in a future release.

- [#469] Throw helpful error when `connect`, `connectFlux`, and `forwardRef` are passed an invalid component.

## [3.4.1](https://github.com/Workiva/over_react/compare/3.4.0...3.4.1)
- [#468] Allow redux.dart version 4

## [3.4.0](https://github.com/Workiva/over_react/compare/3.3.0...3.4.0)
- [#459] Add support for `connect`ed components that use `w_flux` stores and actions.

## [3.3.0](https://github.com/Workiva/over_react/compare/3.2.1...3.3.0)
- connect/forwardRef HOC type checking:
   - Fix error when passing ReactElements of these HOCs into `isComponentOfType`
   - Treat HOC types as subtypes of the components they wrap, as expected.

## [3.2.1](https://github.com/Workiva/over_react/compare/3.2.0...3.2.1)
- [#461] Fix accidental jsification of `Map`/`Function` Dart props in certain cases when using `connect`

## [3.2.0](https://github.com/Workiva/over_react/compare/3.1.7...3.2.0)

- [#439] Add `over_react_redux` example app
- [#447] Add `StrictMode` component
- [#452] Add `built_redux` to Redux transition Docs
- [#453] Fix rem measurement bug

## [3.1.7](https://github.com/Workiva/over_react/compare/3.1.6...3.1.7)

- [#435] Fix issue with `ErrorBoundary` that causes errors thrown within the `render` phase of the component lifecycle to bubble up to parent `ErrorBoundary` components, which resulted in entire consumer applications locking up / crashing / unmounting.
  - __DEPRECATIONS:__ `ErrorBoundaryMixin`, `ErrorBoundaryPropsMixin` and `ErrorBoundaryStateMixin` are deprecated and will be removed in the 4.0.0 release.
    - To create a custom error boundary moving forward, create an HOC that wraps around the `ErrorBoundary` component instead.
- [#433] Refactor `propTypes` tests
- [#440] Make over_react_redux tests compatible with version `^7.1.1` of the redux JS library
- [#442] Remove Dart 2.4.1 phase from the CI build
- [#428] Add examples of components that have `render` methods that return  `Fragment`, `List`, `num` and `String`

## [3.1.6](https://github.com/Workiva/over_react/compare/3.1.5...3.1.6)
- Remove dead code in `UiProps.build` that was unnecessarily slowing down dart2js compilation
- Fix README typos

## [3.1.5](https://github.com/Workiva/over_react/compare/3.1.4...3.1.5)

- Fix `ErrorBoundary` infinite loop when multiple errors are thrown at the same time during remount
- Fix `connect`'s `mapStateToOwnPropsWithProps` not getting called

## [3.1.4](https://github.com/Workiva/over_react/compare/3.1.3...3.1.4)

- Replace usage / mention of `UiComponent2.getPropKey` which had to be deprecated in [the 3.1.2 release](https://github.com/Workiva/over_react/pull/418).
- Add a stub for `UiComponent2.redraw` with a deprecated annotation so that consumers would correctly see it as being deprecated.
  - Previously, this method would not show up as deprecated because certain IDEs would default to the base implementation (`Component.redraw`) - instead of the newer, deprecated `Component2.redraw`.

## [3.1.3](https://github.com/Workiva/over_react/compare/3.1.2...3.1.3)

- Fixes an issue that prevents `UiComponent` instances from being declared as sub-types of `UiComponent2` instances
  via the `subtypeOf` argument in a `Component2()` annotation.

## [3.1.2](https://github.com/Workiva/over_react/compare/3.1.1...3.1.2)

- Restore the public `getPropKey` function that was accidentally made private in the 3.1.0 release.

## [3.1.1](https://github.com/Workiva/over_react/compare/3.1.0...3.1.1)

- Restore the `xmlLang`, `xmlSpace`, `y1`, `y2`, `y` members that were accidentally removed from `SvgProps` in the 3.1.0 release.

## [3.1.0](https://github.com/Workiva/over_react/compare/3.0.0+dart2...3.1.0)

### Full React JS 16.x Component Lifecycle Support

- The new `UiComponent2` classes<sup>＊</sup> replace the now deprecated `UiComponent` classes.

  <sup>＊</sup>_(`UiComponent2`, `UiStatefulComponent2`, `FluxUiComponent2`)_
  - Faster
    - Initial renders ~10% faster
    - Re-renders ~7 - 30% faster
  - Improved developer experience
     - Props and state values now show up in the React DevTools just as they would if you were using React JS, and primitive values (strings, numbers, booleans) can be edited live, just like in React JS!

        ![React DevTools with Component2](https://user-images.githubusercontent.com/1750797/68478015-1259b500-01ec-11ea-92bf-0bd432cd4001.gif)
  - Easier to maintain
  - Easier integration with JS libs
    - `ReactJsComponentFactoryProxy` makes it easy to use JS components with Dart!
      - [Check out this example of MaterialUI components!](https://github.com/cleandart/react-dart/blob/5.1.0-wip/example/js_components/js_components.dart#L115-L145)
  - Supports new lifecycle methods, allowing us to use Concurrent Mode in the future
    - <s>`componentWillMount`</s> => `componentDidMount`
    - <s>`componentWillReceiveProps`</s> => `getDerivedStateFromProps` _(new)_
    - <s>`componentWillUpdate`</s> => `getSnapshotBeforeUpdate` _(new)_
    - `componentDidCatch` / `getDerivedStateFromError` _(new)_
      - Adds support for [error boundaries](https://reactjs.org/docs/error-boundaries.html).
      - OverReact also provides an `ErrorBoundary` component out of the box that you can wrap around your components, and an `ErrorBoundaryMixin` that you can use as a starting point to build your own custom error boundary component!

> [__Learn more about upgrading to `UiComponent2`__](https://github.com/Workiva/over_react/blob/master/doc/ui_component2_transition.md#updating)

### Improved, stable [Context](https://reactjs.org/docs/context.html) API

- _"Context provides a way to pass data through the component tree without having to pass props down manually at every level. … Context is primarily used when some data needs to be accessible by many components at different nesting levels. Apply it sparingly because it makes component reuse more difficult."_

### New `over_react_redux.dart` Library

- To take full advantage of the new stable `Context` API, we have built atop
  the awesome [redux.dart library](https://github.com/johnpryan/redux.dart) to make it easy
  to set up redux provider(s) / consumer(s) for OverReact components that enable granular, targeted updates!
    - Check out [some examples](https://github.com/Workiva/over_react/tree/master/web/over_react_redux)
      by cloning this project locally, running `webdev serve` from the root of the project, and navigating to `http://localhost:8080/over_react_redux/`.
    - Use it in your project by [upgrading your `UiComponent`s to `UiComponent2`](https://github.com/Workiva/over_react/blob/master/doc/ui_component2_transition.md#updating) and importing `package:over_react/over_react_redux.dart`!
- We've even got some sweet [redux dev tools you can use](https://github.com/Workiva/over_react/blob/master/doc/over_react_redux_documentation.md#using-redux-devtools) to make the inspection of connected state a breeze!
  ![over_react_redux.dart developer tools](https://g.recordit.co/NLeAZQkCFm.gif)

> [__Learn more about using over_react_redux.dart__](https://github.com/Workiva/over_react/blob/master/doc/over_react_redux_documentation.md)

### [Portals](https://reactjs.org/docs/portals.html)

- _"Portals provide a first-class way to render children into a DOM node that exists outside the DOM hierarchy of the parent component."_

### [Fragments](https://reactjs.org/docs/fragments.html)

- _"A common pattern in React is for a component to return multiple elements. Fragments let you group a list of children without adding extra nodes to the DOM."_
- `UiComponent.render()` can now return a `ReactFragment` (multiple children) or other values like strings and lists instead of just a single `ReactElement`.

### No more Dart 1 SDK support

- With the release of `3.1.0` comes the end of our `+dart1` / `+dart2` dual releases that we have been
  maintaining for over a year.  Time to upgrade to Dart 2!

> [Full list of 3.1.0 Changes](https://github.com/Workiva/over_react/milestone/3?closed=1)

## 3.0.2

Dependency updates:
- Lower the dart_style constraint from ^1.3.1 to ^1.2.5 to help avoid version lock in downstream packages
- Open up built_value range to include 8.0.0

> Complete `3.0.2` Changesets:
>
> - [Dart 2](https://github.com/Workiva/over_react/compare/3.0.1+dart2...3.0.2+dart2)
> - Dart 1 (No Changes)

## 3.0.1

- Lower the Dart SDK lower-bound to `2.4.0`. It was accidentally raised to `2.4.1` in the 3.0.0 release.

> Complete `3.0.1` Changesets:
>
> - [Dart 2](https://github.com/Workiva/over_react/compare/3.0.0+dart2...3.0.1+dart2)
> - Dart 1 (No Changes)

## 3.0.0

__ReactJS 16.x Support__

- Support for the new / updated lifecycle methods from ReactJS 16 [will be released in version `3.1.0`](https://github.com/Workiva/over_react/milestone/3).

> Complete `3.0.0` Changesets:
>
> - [Dart 2](https://github.com/Workiva/over_react/compare/2.7.0+dart2...3.0.0+dart2)
> - [Dart 1](https://github.com/Workiva/over_react/compare/2.7.0+dart1...3.0.0+dart1)

> __[Full List of Breaking Changes](https://github.com/Workiva/over_react/pull/408)__

## 2.7.0

> Complete `2.7.0` Changsets:
>
> - [Dart 2](https://github.com/Workiva/over_react/compare/2.6.1+dart2...2.7.0+dart2)
> - [Dart 1](https://github.com/Workiva/over_react/compare/2.6.1+dart1...2.7.0+dart1)

* This release brings in the `SafeRenderManager` utilities added to the 3.x alpha line-of-release via [#390]

## 2.7.0

> Complete `2.7.0` Changsets:
>
> - [Dart 2](https://github.com/Workiva/over_react/compare/2.6.1+dart2...2.7.0+dart2)
> - [Dart 1](https://github.com/Workiva/over_react/compare/2.6.1+dart1...2.7.0+dart1)

* This release brings in the `SafeRenderManager` utilities added to the 3.x alpha line-of-release via [#390]

## 2.6.1

> Complete `2.6.1` Changsets:
>
> - [Dart 2](https://github.com/Workiva/over_react/compare/2.6.0+dart2...2.6.1+dart2)
> - Dart 1 (No Changes)

* [#382] Update prop typedef to work around [Dart 2.6 compiler regression](https://github.com/dart-lang/sdk/issues/38880)

## 2.6.0

> Complete `2.6.0` Changsets:
>
> - [Dart 2](https://github.com/Workiva/over_react/compare/2.5.3+dart2...2.6.0+dart2)
> - [Dart 1](https://github.com/Workiva/over_react/compare/2.5.3+dart1...2.6.0+dart1)

* Adds a placeholder prop API to mirror the 3.x ErrorBoundary APIs ([#370]) added to configure logging.
  The API is not wired up in 2.x, but will make the transition for consumers to 3.x smoother.

## 2.5.3

> Complete `2.5.3` Changsets:
>
> - [Dart 2](https://github.com/Workiva/over_react/compare/2.5.2+dart2...2.5.3+dart2)
> - Dart 1 (no changes)

* [#363] Dart 2 Widen `analyzer` dependency range

## 2.5.2

> Complete `2.5.2` Changesets:
>
> - [Dart 2](https://github.com/Workiva/over_react/compare/2.5.1+dart2...2.5.2+dart2)
> - Dart 1 (no changes)

* [#333] Expand upper-bound of `quiver` dependency to `<3.0.0`

## 2.5.1

> Complete `2.5.1` Changesets:
>
> - [Dart 2](https://github.com/Workiva/over_react/compare/2.5.0+dart2...2.5.1+dart2)
> - Dart 1 (no changes)

* Increase Dart SDK dependency lower-bound to `2.4.0`

## 2.5.0

> Complete `2.5.0` Changesets:
>
> - [Dart 2](https://github.com/Workiva/over_react/compare/2.4.4+dart2...2.5.0+dart2)
> - [Dart 1](https://github.com/Workiva/over_react/compare/2.4.2+dart1...2.5.0+dart1)

* [#327] Add support for `SyntheticAnimationEvent` / `SyntheticTransitionEvent`

## 2.4.4

> Complete `2.4.4` Changesets:
>
> - [Dart 2](https://github.com/Workiva/over_react/compare/2.4.3+dart2...2.4.4+dart2)
> - Dart 1 (no changes)

* [#310] Upgrade to dart 2.4, analyzer 0.36.x, and build_web_compilers 2.x

## 2.4.3

> Complete `2.4.3` Changesets:
>
> - [Dart 2](https://github.com/Workiva/over_react/compare/2.4.2+dart2...2.4.3+dart2)
> - Dart 1 (no changes)

* [#302] The builder now warns if an `.over_react.g.dart` part directive is found
  in a file that does not need one (i.e. it does not produce any generated output).
* [#306] The handler chaining utils (e.g. `domEventCallbacks`, `Callback1Arg`, etc.)
  have been updated to accommodate the breaking language change in Dart 2.4
  around covariance of type variables used in super-interfaces.

## 2.4.2

> Complete `2.4.2` Changesets:
>
> - [Dart 2](https://github.com/Workiva/over_react/compare/2.4.1+dart2...2.4.2+dart2)
> - [Dart 1](https://github.com/Workiva/over_react/compare/2.4.1+dart1...2.4.2+dart1)

* [#288] Downgrade parse error to fine so as to not fail build unnecessarily.
* [#292] Update `react` dependency to version `^4.7.0`, and remove references to deprecated `jsify`, `getProperty` and `setProperty` members.
* [#294] Fix issue with `AbstractTransitionComponent` that causes ReactJS `setState` warnings to appear in the browser console.

## 2.4.1

> Complete `2.4.1` Changesets:
>
> - [Dart 2](https://github.com/Workiva/over_react/compare/2.4.0+dart2...2.4.1+dart2)
> - Dart 1 (no changes)

* [#281] Upgrade to `analyzer ^0.35.0`.

## 2.4.0

> Complete `2.4.0` Changesets:
>
> - [Dart 2](https://github.com/Workiva/over_react/compare/2.3.1+dart2...2.4.0+dart2)
> - Dart 1 (no changes)

* [#280] Optimize the over_react builder to avoid unnecessary asset reads.
  Informal profiling in a large codebase that consumes over_react has shown in
  the best case a speed up on rebuilds from ~1 minute to ~2 seconds, and in the
  worst case no difference at all.

## 2.3.1

> Complete `2.3.1` Changesets:
>
> - [Dart 2](https://github.com/Workiva/over_react/compare/2.3.0+dart2...2.3.1+dart2)
> - [Dart 1](https://github.com/Workiva/over_react/compare/2.3.0+dart1...2.3.1+dart1)

* [#272] Add `min-height: 0` to `ResizeSensor` wrapper nodes to fix issues with it not shrinking in a flexbox layout

## 2.3.0

> Complete `2.3.0` Changesets:
>
> - [Dart 2](https://github.com/Workiva/over_react/compare/2.2.0+dart2...2.3.0+dart2)
> - [Dart 1](https://github.com/Workiva/over_react/compare/2.2.0+dart1...2.3.0+dart1)

* [#266] Add `ErrorBoundary` Component
  > This component does not actually hook into any ReactJS 16 lifecycle yet. It won't until support for ReactJS 16 is added to react-dart in version 5.0.0, and to over_react in version 3.0.0.

## 2.2.0

> Complete `2.2.0` Changesets:
>
> - [Dart 2](https://github.com/Workiva/over_react/compare/2.1.0+dart2...2.2.0+dart2)
> - [Dart 1](https://github.com/Workiva/over_react/compare/2.1.0+dart1...2.2.0+dart1)

- [#249] Warn consumers about props / state mutation
  - Directly mutating props and state is an antipattern and can cause unpredictable rendering.
      Avoiding this will be especially important for components to behave correctly in React 16's [concurrent mode](https://reactjs.org/blog/2018/11/27/react-16-roadmap.html#react-16x-q2-2019-the-one-with-concurrent-mode).

- [#255] Update for future compatibility with `react` 5.0.0

## 2.1.0

> Complete `2.1.0` Changesets:
>
> - [Dart 2](https://github.com/Workiva/over_react/compare/2.0.0+dart2...2.1.0+dart2)
> - Dart 1 (no changes)

- [#249] Warn consumers about props / state mutation
  - Directly mutating props and state is an antipattern and can cause unpredictable rendering.
      Avoiding this will be especially important for components to behave correctly in React 16's [concurrent mode](https://reactjs.org/blog/2018/11/27/react-16-roadmap.html#react-16x-q2-2019-the-one-with-concurrent-mode).

- [#254] Add IDE snippets (WebStorm/IntelliJ and VSCode) for Dart2-only
  component boilerplate.

- [#253] Fix a bug that would cause a runtime exception for consumers that are
  leveraging the backwards-compatible component boilerplate when mixing in a
  `@PropsMixin` or `@StateMixin` from this package.

- [#256] Workaround a Dart Dev Compiler bug that affects private props/state
  members and classes.

- [#252] Workaround the following Dart Dev Compiler bug that results in
  incorrect behavior in certain scenarios when using uninitialized props/state
  fields: [dart-lang/sdk#36052](https://github.com/dart-lang/sdk/issues/36052)

- [#251] Update the builder's `auto_apply` option to `dependents` instead of
  `all_packages`. This means it will only run on packages that explicitly
  declare a dependency on `over_react`, which makes more sense for the purpose
  of this builder _and_ is more performant because it runs on fewer packages.

- [#250] Fail CI if changes are detected after running a build via
  `pub run build_runner build`. This ensures that we don't forget to commit
  changes to generated files.

## 2.0.0

> [Complete `2.0.0` Changeset](https://github.com/Workiva/over_react/compare/1.31.0...2.0.0)

This release adds support for Dart 2 while retaining backwards-compatibility
with Dart 1, **but it requires changes to consumer's component code.**

> Note: If you intend to consume this version of over_react on Dart 1 and Dart 2
> in the same codebase, **do not** remove the `transformers` section from your
> `pubspec.yaml`. This section is ignored on Dart 2, but will still be needed on Dart 1

__Breaking Changes__

* In order to add support for Dart 2, consumers need to update their over_react
    component code! Please see our [Dart 2 migration guide](https://github.com/Workiva/over_react/blob/master/doc/dart2_migration.md)
    for more information.

    We've created a codemod tool that will automatically update your code:

    ```bash
    # On Dart 2.1.0
    $ pub global activate over_react_codemod ^1.0.2

    # If you need backwards-compatibility with Dart 1:
    $ pub global run over_react_codemod:dart2_upgrade --backwards-compat

    # Or, if you are okay with dropping Dart 1 support:
    $ pub global run over_react_codemod:dart2_upgrade
    ```

    The tool (and additional info) can be found here: https://github.com/Workiva/over_react_codemod/

* Removals:
  * `getJsProps()` - use `getProps()` instead
  * `$Props` and `$PropKeys` - see the migration guide above

## 1.33.2

* [#292] Update `react` dependency to version `^4.7.0`, and remove references to deprecated `jsify`, `getProperty` and `setProperty` members.
* [#294] Fix issue with `AbstractTransitionComponent` that causes ReactJS `setState` warnings to appear in the browser console.



## 1.33.1

* [#272] Add `min-height: 0` to `ResizeSensor` wrapper nodes to fix issues with it not shrinking in a flexbox layout

## 1.33.0

> [Complete `1.33.0` Changeset](https://github.com/Workiva/over_react/compare/1.32.0...1.33.0)

* [#266] Add `ErrorBoundary` Component
  > This component does not actually hook into any ReactJS 16 lifecycle yet. It won't until support for ReactJS 16 is added to react-dart in version 5.0.0, and to over_react in version 3.0.0.

## 1.32.0

> [Complete `1.32.0` Changeset](https://github.com/Workiva/over_react/compare/1.31.0...1.32.0)

* [#249] Warn consumers about props / state mutation
  * Directly mutating props and state is an antipattern and can cause unpredictable rendering.
      Avoiding this will be especially important for components to behave correctly in React 16's [concurrent mode](https://reactjs.org/blog/2018/11/27/react-16-roadmap.html#react-16x-q2-2019-the-one-with-concurrent-mode).

## 1.31.0

> [Complete `1.31.0` Changeset](https://github.com/Workiva/over_react/compare/1.30.2...1.31.0)

__Deprecations__

* [#230] Deprecate the following APIs (they will be removed in 2.0.0):
  * `getJsProps()` - use `getProps()` instead.
  * `$Props` and `$PropKeys` - see the [Dart 2 migration guide](https://github.com/Workiva/over_react/blob/master/doc/dart2_migration.md)
    for more information.

* [#207] Override `call()` instead of `noSuchMethod()` in the `UiProps` class.
    This was a requirement for Dart 2 compatibility, but also serves as an
    improvement - by no longer overriding `noSuchMethod()`, we will no longer be
    obscuring certain analyzer errors that should be seen by consumers.

## 1.30.2

> [Complete `1.30.2` Changeset](https://github.com/Workiva/over_react/compare/1.30.1...1.30.2)

__Bug Fixes__

* [#222] Fix the initializer validation for component factories and the static
  `meta` field on props and state classes.

## 1.30.1

> [Complete `1.30.1` Changeset](https://github.com/Workiva/over_react/compare/1.30.0...1.30.1)

__Bug Fixes__

* [#220] Fix an issue for Dart 2 compatibility with how the transformer handles
  props and state mixins that have generic type parameters.

__Tech-Debt__

* [#219] Remove `dart:mirrors` usages from tests (necessary for Dart 2
  compatibility).

__Documentation__

* [#210] Add a [Dart 2 migration guide](https://github.com/Workiva/over_react/blob/master/doc/dart2_migration.md).
* [#209] Add [Dart 1 / 2 code snippets for VSCode and WebStorm/IntelliJ](https://github.com/Workiva/over_react/blob/master/snippets/README.md).

## 1.30.0

> [Complete `1.30.0` Changeset](https://github.com/Workiva/over_react/compare/1.29.0...1.30.0)

__New Features__

* [#196] Add `componentDefaultProps` getter to `UiProps` for retrieving the
  immutable map view of a component's default props. This is an alternative to
  constructing a `UiComponent` directly and calling `getDefaultProps()`, which
  will no longer work in Dart 2.

* [#208] Add `typedDefaultPropsFor(factory)` utility function to easily obtain
  a typed view of the immutable default props for any `UiFactory`. This is
  effectively a strongly-typed version of the above `componentDefaultProps`
  getter.

__Improvements__

* [#200] [#201] [#205] [#208] Update the transformer to support new `over_react`
  component boilerplate that is compatible with both Dart 1 and Dart 2. This is
  the first step towards Dart 2 compatibility. For more information, see [#210].

## 1.29.0

> [Complete `1.29.0` Changeset](https://github.com/Workiva/over_react/compare/1.28.0...1.29.0)

__Bug fixes__

* [#197] Mount the rem-change-detecting node for a `ResizeSensor` asynchronously to prevent react from getting into a bad state

__New Features__

* [#195]: Add hooks for Flux component redraws that occur in response to store updates: `listenToStoreForRedraw`/`handleRedrawOn`
    * Implements the stuff that was missed in [#193]


## 1.28.0

> [Complete `1.28.0` Changeset](https://github.com/Workiva/over_react/compare/1.27.0...1.28.0)

__Bug fixes__

* [#193] Fix missing super calls in Flux component lifecycle methods that prevented disposal and prop validation

__New Features__

* [#193]: ~~Add hooks for Flux component redraws that occur in response to store updates: `listenToStoreForRedraw`/`handleRedrawOn`~~
    * _Actually implemented via [#195] in `1.29.0`_

__Improvements__

* [#192]: Make return type of `getDartComponent` generic
* [#190]: Merge `style` prop into styles applied to the top-level ResizeSensor node


## 1.27.0

> [Complete `1.27.0` Changeset](https://github.com/Workiva/over_react/compare/1.26.2...1.27.0)

__New Features__

* [#187]: New `ResizSensorProps.onDetachedMountCheck` prop callback and `ResizeSensorComponent.forceResetDetachedSensor` method

__Improvements__

* [#188]: Use `isNotEmpty` instead of `length == 0` check
    * _Thanks @teresy!!!_


## 1.26.2

__Bug fixes__

* [5fb73f](https://github.com/Workiva/over_react/commit/5fb73f26f92182ebd5c45c2ad5bb015a662bc3b4) Make rem change sensor container is `overflow:hidden` so it doesn't interfere with the page layout

## 1.26.1

__Dependency Updates__

* [e8fc86](https://github.com/Workiva/over_react/commit/e8fc86c9748c4cfb8af7bde91b0959827a5a7a63) Loosen lower bound of `built_value`
    * built_value `>=4.6.1 <5.2.0` (was `>=5.1.3 <5.2.0`)

## 1.26.0

> [Complete `1.26.0` Changeset](https://github.com/Workiva/over_react/compare/1.25.0...1.26.0)

__New Features__

* [#178]: Automatic document root font-size change detection in Google Chrome to overcome https://bugs.chromium.org/p/chromium/issues/detail?id=429140

__Dependency Updates__

* [881c0c](https://github.com/Workiva/over_react/commit/881c0ca0806d265ad7baf1f45aace632561ab05c) Tighten version constraints to speed up pub get
    * analyzer `>=0.30.0+4 <=0.31.0` (was `>=0.30.0 <=0.31.0`)
    * built_redux `^7.4.2` (was `^7.4.1`)
    * built_value `>=5.1.3 <5.2.0` (was `>=4.2.0 <5.2.0`)
    * js `^0.6.1+1` (was `^0.6.0`)
    * logging `>=0.11.3+2 <1.0.0` (was `>=0.11.3+1 <1.0.0`)
    * meta `^1.1.6` (was `^1.0.4`)
    * path `^1.5.1` (was `^1.4.1`)
    * react `^4.4.2` (was `^4.4.1`)
    * source_span `^1.4.1` (was `^1.4.0`)
    * transformer_utils `^0.1.5` (was `^0.1.1`)
    * w_common `^1.13.0` (was `^1.10.0`)
    * w_flux `^2.9.5` (was `^2.7.1`)
    * platform_detect `^1.3.4` (was `^1.3.2`)
    * quiver `>=0.25.0 <=0.28.0` (was `>=0.21.4 <=0.28.0`)

__Tech Debt__

* [#179]: Update CI build


## 1.25.0

> [Complete `1.25.0` Changeset](https://github.com/Workiva/over_react/compare/1.24.1...1.25.0)

__New Features__

* [#167]: New `ClassNameBuilder.merge` method and `ClassNameBuilder.merged` constructor.
* [#168]: Expose `react_wrappers` library that was previously only available via a `src/` import.


## 1.24.0

> [Complete `1.24.0` Changeset](https://github.com/Workiva/over_react/compare/1.23.1...1.24.0)

__Dependency Updates__

* [#153] react `^4.3.0` (was `^3.7.0`)
* [#151]
    * built_redux `^7.4.1` (was `>=6.1.0 <8.0.0`)
    * built_value `>=4.2.0 <5.2.0` (was `>=4.2.0 <6.0.0`)

__New Features__

* [#154]: Expose `react_dom.render`/`react_dom.unmountComponentAtNode` from the react library

__Tech Debt__

* [#151] Prepare for Dart 2 SDK
    * Address Dart 2.x SDK lints / warnings that do not constitute breaking changes
    * Address `DisposableManagerV6` deprecation
    * `UiProps` and `UiState` now extend from `MapBase`


## 1.24.1

> [Complete `1.24.1` Changeset](https://github.com/Workiva/over_react/compare/1.24.0...1.24.1)

__Dependency Updates__

* w_common `^1.10.0` (was `^1.8.0`)
* react `^4.4.1` (was `^4.3.0`)

__Tech Debt__

* Address `ReactComponentFactory` deprecation
* Address `findRenderedComponentWithType` deprecation

## 1.24.0

> [Complete `1.24.0` Changeset](https://github.com/Workiva/over_react/compare/1.23.1...1.24.0)

__Dependency Updates__

* [#153] react `^4.3.0` (was `^3.7.0`)
* [#151]
    * built_redux `^7.4.1` (was `>=6.1.0 <8.0.0`)
    * built_value `>=4.2.0 <5.2.0` (was `>=4.2.0 <6.0.0`)

__New Features__

* [#154]: Expose `react_dom.render`/`react_dom.unmountComponentAtNode` from the react library

__Tech Debt__

* [#151] Prepare for Dart 2 SDK
    * Address Dart 2.x SDK lints / warnings that do not constitute breaking changes
    * Address `DisposableManagerV6` deprecation
    * `UiProps` and `UiState` now extend from `MapBase`


## 1.23.1

> [Complete `1.23.1` Changeset](https://github.com/Workiva/over_react/compare/1.23.0...1.23.1)

__Dependency Updates__
* [#149]: Dependency Maintenance:
    * __Dart SDK__ now `>=1.24.2 <2.0.0`, was `>=1.24.2`
    * Dependencies:
        * __analyzer__ now `>=0.30.0 <=0.31.0`, was `>=0.30.0 <0.31.0`
        * __barback__ now `>=0.15.2 <=0.15.2+14`, was `^0.15.0`
        * __quiver__ now `>=0.21.4 <=0.28.0`, was `>=0.21.4 <0.26.0`
    * Dev Dependencies:
        * __coverage__ now `>=0.7.2 <0.11.0`, was `^0.7.2`
        * __dependency_validator__ now `^1.1.0`, was `^1.0.0`
        * __mockito__ now `^2.0.0`, was `^0.11.0`
        * __test__ now `^0.12.32+1`, was `^0.12.24`

## 1.23.0

> [Complete `1.23.0` Changeset](https://github.com/Workiva/over_react/compare/1.22.0...1.23.0)

__Dependency Updates__
* [#145]: Widen built_value version constraint: now `>=4.2.0 <6.0.0`, was `^4.2.0`

__New Features__
* [#144]: Move `BuiltReduxUiComponent`/`BuiltReduxUiProps` out of @experimental
    * __Warning:__ This will be deprecated in an upcoming release in favor of a different approach to creating a `built_redux` component.

## 1.22.0

> [Complete `1.22.0` Changeset](https://github.com/Workiva/over_react/compare/1.21.0...1.22.0)

__New Features__
* [#142]: Do not execute prop validation logic in dart2js code

## 1.21.0

> [Complete `1.21.0` Changeset](https://github.com/Workiva/over_react/compare/1.20.2...1.21.0)

__New Features__
* [#140]: Add an option to make `BuiltReduxUiComponent` "pure"

## 1.20.2

> [Complete `1.20.2` Changeset](https://github.com/Workiva/over_react/compare/1.20.1...1.20.2)

__Tech Debt__
* [#137]: Get rid of dart2js compiler warnings

## 1.20.1

> [Complete `1.20.1` Changeset](https://github.com/Workiva/over_react/compare/1.20.0...1.20.1)

__Misc__
* [#133]: Update logger name standard.

## 1.20.0

> [Complete `1.20.0` Changeset](https://github.com/Workiva/over_react/compare/1.19.0...1.20.0)

__New Features__
* [#128]: Add `UiPropsMapView`.

__Misc__
* [#129]: Add CODEOWNERS file.

## 1.19.0

> [Complete `1.19.0` Changeset](https://github.com/Workiva/over_react/compare/1.18.1...1.19.0)

__Dependency Updates__

* [#126]: Update minimum Dart SDK version to `1.24.2`.

__New Features__
* [#118]: Add `BuiltReduxUiComponent` and `BuiltReduxUiProps`.
  - These classes are considered unstable and can be imported via `import "package:over_react/experimental.dart";`

__Tech Debt__
* [#126]: Use dependency_validator.

## 1.18.1

> [Complete `1.18.1` Changeset](https://github.com/Workiva/over_react/compare/1.18.0...1.18.1)

__Bug fixes__
* Fix regression in `prop_mixins.dart` introduced by [#119].

## 1.18.0

> [Complete `1.18.0` Changeset](https://github.com/Workiva/over_react/compare/1.17.0...1.18.0)

__Improvements__
* [#177]: Improve error message when UiState classes aren't set up properly.

__New Features__
* [#119]: More convenient ubiquitous access of DOM/aria props.
* [#120]: Transition in/out-specific config, test attributes.

## 1.17.0

> [Complete `1.17.0` Changeset](https://github.com/Workiva/over_react/compare/1.16.2...1.17.0)

__New Features__

* [#115]: Add 4-argument callback utils

## 1.16.2

> [Complete `1.16.2` Changeset](https://github.com/Workiva/over_react/compare/1.16.1...1.16.2)

__Bug fixes__

* [#110]: Revert bugfixes that can cause FluxUiComponent rendering regressions:
    * ~~[#108]: Fix case where `setState` and store trigger only result in one `FluxUiComponent` render~~
    * ~~[#103]: `FluxUiComponent` redraws only once when store triggers along with ancestor rerender.~~

## 1.16.1

> [Complete `1.16.1` Changeset](https://github.com/Workiva/over_react/compare/1.16.0...1.16.1)

__Bug fixes__

* [#108]: Fix case where `setState` and store trigger only result in one `FluxUiComponent` render

## 1.16.0

> [Complete `1.16.0` Changeset](https://github.com/Workiva/over_react/compare/1.15.1...1.16.0)

__Dependency Updates__

* w_common `^1.8.0` (was `^1.6.0`)
* w_flux `^2.9.0` (was `^2.7.1`)

__New Features__

* [#104]: Update `UiComponent` to implement `DisposableManagerV6`.


__Improvements__

* [#103]: `FluxUiComponent` redraws only once when store triggers along with ancestor rerender.


__Tech Debt__

* [#105]: Add warning for incorrect usage of `getDartComponent`.

&nbsp;

## 1.15.1

> [Complete `1.15.1` Changeset](https://github.com/Workiva/over_react/compare/1.15.0...1.15.1)

__Tech Debt__

* [#97]: Improve some documentation comments.
* [#95]: Move internal test utils to [over_react_test](https://github.com/Workiva/over_react_test/pull/11), and consume them.

&nbsp;

## 1.15.0

> [Complete `1.15.0` Changeset](https://github.com/Workiva/over_react/compare/1.14.0...1.15.0)

__New Features__

* [#88]: Add `validateProps` method to `UiComponent`
  * Will automatically validate props annotated with `@requiredProp`
    within `componentWillMount` and `componentWillReceiveProps`

__Tech Debt__

* [#94]: Address deprecations from `package:test`
* [#98]: Fix misleading typo in overridden parameter name

__Misc__

* [#73]: Add callout for the [OverReact Snippet VS Code Extension](https://marketplace.visualstudio.com/items?itemName=JaceHensley.over-react-snippets)

&nbsp;

## 1.14.0

> [Complete `1.14.0` Changeset](https://github.com/Workiva/over_react/compare/1.13.0...1.14.0)

__Dependency Updates__

* react `^3.4.3` (was `^3.4.1`)
* w_common `^1.6.0` (new)

__New Features__

* [#91]: Implement [`DisposableManagerV3`](https://github.com/Workiva/w_common/blob/master/lib/src/common/disposable_manager.dart#L71) for `UiComponent`
  * Assists with cleaning up streams and other data structures that won't
    necessarily be garbage collected without some manual intervention.

__Misc__

* [#92]: Update prop error message to make it more DDC friendly

&nbsp;

## 1.13.0

> [Complete `1.13.0` Changeset](https://github.com/Workiva/over_react/compare/1.12.1...1.13.0)

__Dependency Updates__

* [#89]: quiver `>=0.21.4 <0.26.0` (was `>=0.21.4 <0.25.0`)

__New Features__

* [#87]: Make `DomProps`/`SvgProps` implement `UiProps` for more convenient DDC typing

__Misc__

* [#86]: Get tests passing using the DDC
* [#83]: Use `over_react_test`

&nbsp;

## 1.12.1

> [Complete `1.12.1` Changeset](https://github.com/Workiva/over_react/compare/1.12.0...1.12.1)

__Bug fixes__

- Bump min source_span to version w/ `SourceFile.fromString`

&nbsp;

## 1.12.0

> [Complete `1.12.0` Changeset](https://github.com/Workiva/over_react/compare/1.11.2...1.12.0)

__Strong Mode / Dart Dev Compiler__

* [#81]: Make transformer output strong mode clean.
  * Closes [#14]
* [#82]: Implement workarounds necessary to make OverReact-based code able to be compiled by the Dart Dev Compiler _("DDC")_.
  * _See new [transformer options documentation](https://github.com/Workiva/over_react/blob/master/lib/src/transformer/README.md#transformer-options) for more information._

&nbsp;

## 1.11.2

> [Complete `1.11.2` Changeset](https://github.com/Workiva/over_react/compare/1.11.1...1.11.2)

__Bug Fixes__

* [e805b7](https://github.com/Workiva/over_react/commit/e805b79b56f90989194ebf0a7951357e7b40f75c): Null-coalesce `isDisposedOrDisposing` to ease consumer test breakages.

&nbsp;

## 1.11.1

> [Complete `1.11.1` Changeset](https://github.com/Workiva/over_react/compare/1.11.0...1.11.1)

__Bug Fixes__

* Revert _[#77]: Update `FluxUiComponent` subscriptions when new `props` are received._
    * Reverted since this broke subclasses that weren't calling super in lifecycle methods `componentWillReceieveProps` and `componentDidUpdate`
    * Keep `@mustCallSuper` annotations from this changeset

&nbsp;

## 1.11.0

> [Complete `1.11.0` Changeset](https://github.com/Workiva/over_react/compare/1.10.0...1.11.0)

__New Features__

* [#76]: Add support for [`covariant`](https://news.dartlang.org/2017/02/dart-122-faster-tools-assert-messages.html) props / state fields.
  * Closes [#49]

__Bug Fixes__

* [#77]: Update `FluxUiComponent` subscriptions when new `props` are received.

__Tech Debt Paid__

* [#75]: Audit the lib for any memory leak sources, and fortify it against future ones.

__Misc__

* [#72]: Add logging message when a race condition causes `BatchedRedraws` to mount a `FluxUiComponent` asynchronously after the `store` has already been disposed.
    * _Thanks @tomconnell-wf!_

&nbsp;

## 1.10.0

> [Complete `1.10.0` Changeset](https://github.com/Workiva/over_react/compare/1.9.2...1.10.0)

__Improvements__

* [#69]: New top-level `getSelectionStart` function to normalize `selectionStart` across browsers for both
  `TextInputElement`s and `TextAreaElement`s


__Tech Debt Paid__

* [#68]: Declare explicitly-used transitive imports in `pubspec.yaml`
* [#70]: Don't run `ValidationUtil`-related tests in dart2js

&nbsp;

## 1.9.2

> [Complete `1.9.2` Changeset](https://github.com/Workiva/over_react/compare/1.9.1...1.9.2)

__Dependency Updates__

* analyzer `>=0.26.1+3 <0.31.0` (was `>=0.26.1+3 <0.30.0`)

&nbsp;

## 1.9.1

> [Complete `1.9.1` Changeset](https://github.com/Workiva/over_react/compare/1.9.0...1.9.1)

__Bug Fixes__

* [#66]: Fix regression with transitions not completing in consumers of `AbstractTransitionComponent` that don't call `super.componentDidMount`

&nbsp;

## 1.9.0

> [Complete `1.9.0` Changeset](https://github.com/Workiva/over_react/compare/1.8.0...1.9.0)

__Improvements__

* [#60]: Provide easy access to DOM node in `ValidationUtil.warn` messages
* [#61]: Export some `react` library members and add capturing event handlers
  * Export `setClientConfiguration` and `ReactElement`
  * Export all `Synthetic*Event` classes
  * Add capturing event handlers supported by ReactJS


__Bug Fixes__

* [#58]: Fix issue with the `transitionend` warning (_added via [#55]_) sometimes firing when it shouldn't
* [#59]: Ensure `AbstractTransitionComponent` does not call `setState` while in the process of unmounting
  * _Thanks @joshbeam-wf!!!_
* [#65] Work around Dart 1.23 strong mode issue with `MapViewMixin`


&nbsp;

## 1.8.0

> [Complete `1.8.0` Changeset](https://github.com/Workiva/over_react/compare/1.7.0...1.8.0)

__Bug Fixes__

* [#54]: Fix strong mode warning
* [#55]: Fix issue with `AbstractTransitionComponent` causing components to hang when the `transitionend` event never fires.


&nbsp;

## 1.7.0

> [Complete `1.7.0` Changeset](https://github.com/Workiva/over_react/compare/1.6.0...1.7.0)

__Deprecations__

* [#51]: Deprecate the `@Required()` annotation since it conflicts with the `meta` package. Replaced by:
    * arguments to the `Accessor` annotation:
        ```dart
        @Accessor(isRequired: true, isNullable: true, requiredErrorMessage: 'foo')
        ```

    * shorthand aliases: `@requiredProp`/`@nullableRequiredProp`

__Bug Fixes__

* [#52]: Eliminate dart2js warnings on component props classes


&nbsp;

## 1.6.0

> [Complete `1.6.0` Changeset](https://github.com/Workiva/over_react/compare/1.5.0...1.6.0)

* [#48]: Improved `getProps()` functionality.
  * Allows you to traverse wrapper components by setting the named parameter `traverseWrappers` to `true`.


&nbsp;

## 1.5.0

> [Complete `1.5.0` Changeset](https://github.com/Workiva/over_react/compare/1.4.0...1.5.0)

__Improvements__

* [#46]: Add `ResizeSensorProps.quickMount` flag for better performance when sensors are mounted often
* Make `getProp`, `getProps`, and `modifyProps` conditional based on the named parameter `shouldAdd`/`shouldModify`.

__Dependency Updates__

* Add missing quiver dependency (now depends on quiver `>=0.21.4 <0.25.0`)
* Broaden analyzer dependency range to `>=0.26.1+3 <0.30.0` (was `>=0.26.1+3 <0.28.0`)



&nbsp;

## 1.4.0

> [Complete `1.4.0` Changeset](https://github.com/Workiva/over_react/compare/1.3.0...1.4.0)

__[#40]: Sync changes from original private repo library__
  > _This is the last time we'll do this - as the original library has now been completely switched over to use `over_react`_

  * __Switched dependency__ from `browser_detect` to our
  [new `platform_detect` library](https://github.com/Workiva/platform_detect)!

  * __Improved__ `toString` method of `DebugFriendlyConstant`.
  * __Improved__ `setSelectionRange` polyfill to avoid https://github.com/dart-lang/sdk/issues/22967

  * __Added__ typedef for `ElementCallback` and `ResizeSensorHandler`.
  * __Added__ `newStyleFromProps` utility function.
  * __Added__ `getPropKey` utility function.
    * Allows you to get a namespaced prop key dynamically!



__Miscellaneous__

  * [#28]: Run unit tests in dart2js on CI
  * [#37]: Update formatting guidelines WRT dartfmt and trailing commas


&nbsp;

## 1.3.0

> [Complete `1.3.0` Changeset](https://github.com/Workiva/over_react/compare/1.2.0...1.3.0)

__React JS Upgrade__

  * [#31]: Upgrade to
    [React JS `15.4.x`](https://github.com/facebook/react/releases/tag/v15.4.0) via
    [react-dart `3.1.0`](https://github.com/cleandart/react-dart/pull/108).
  * [#27]: Add missing SVG elements
    _(e.g. `Dom.foreignObject` pointed out by @kasperpeulen)_

__We are now on Gitter!__

  * [#33]: Implement vehicle for community discussion
    ([on Gitter](https://gitter.im/over_react/Lobby)).
    _Thanks for [the suggestion](https://github.com/Workiva/over_react/issues/32) @jtrunick!_


&nbsp;

## 1.2.0

> [Complete `1.2.0` Changeset](https://github.com/Workiva/over_react/compare/1.1.1...1.2.0)

__Strong Mode__

  * [#15]: Make `over_react` code "strong mode" compliant!
    * We will be working in the near future to make the code generated by our transformer compliant as well.

__Dependency Updates__

  * [#23]: Update minimum Dart SDK version to `1.19.1`.
  * [#15]: Update minimum `react` package version to `3.0.1`.

__Bug Fixes__

  * [#17]: Add missing `browser_detect` dependency.
    * _Thanks [@denniskaselow](https://github.com/denniskaselow)!_

__Documentation__

  * [#16]: Fix typos in readme.
    * _Thanks [@denniskaselow](https://github.com/denniskaselow) / [@johncblandii](https://github.com/johncblandii)!_
  * [#20]: Improve PR / Issue templates.



&nbsp;

## 1.1.1

> [Complete `1.1.1` Changeset](https://github.com/Workiva/over_react/compare/1.1.0...1.1.1)

  * [#6]: Add contributor documentation.
  * [#7]: Allow "unsupported" units to be passed to the `toRem` and `toPx` functions.



&nbsp;

## 1.1.0

> [Complete `1.1.0` Changeset](https://github.com/Workiva/over_react/compare/1.0.2...1.1.0)

__New Features__

  * [#10]: Add `FluxUiComponent` and `FluxUiStatefulComponent`.
    * Enables consumers to build UI components with a uni-directional data flow via the
      [w_flux](https://github.com/workiva/w_flux) library.

__Misc__

  * [#8]: Add a stateful UI component demo.
  * [#9]: Fix CI build fragility.



&nbsp;

## 1.0.2

> [Complete `1.0.2` Changeset](https://github.com/Workiva/over_react/compare/1.0.1...1.0.2)

  * [#5]: Add some Bootstrap UI components to `web/` to demonstrate what can be built using OverReact.



&nbsp;

## 1.0.1

> [Complete `1.0.1` Changeset](https://github.com/Workiva/over_react/compare/1.0.0...1.0.1)

  * Add test coverage for the `constants`, `dom_util`, `guid_util` and `event_helpers` libraries.



&nbsp;

## 1.0.0

Initial public release of the library.




[#1]: https://github.com/Workiva/over_react/pull/1
[#2]: https://github.com/Workiva/over_react/pull/2
[#3]: https://github.com/Workiva/over_react/pull/3
[#4]: https://github.com/Workiva/over_react/pull/4
[#5]: https://github.com/Workiva/over_react/pull/5
[#6]: https://github.com/Workiva/over_react/pull/6
[#7]: https://github.com/Workiva/over_react/pull/7
[#8]: https://github.com/Workiva/over_react/pull/8
[#9]: https://github.com/Workiva/over_react/pull/9
[#10]: https://github.com/Workiva/over_react/pull/10
[#11]: https://github.com/Workiva/over_react/pull/11
[#12]: https://github.com/Workiva/over_react/pull/12
[#13]: https://github.com/Workiva/over_react/pull/13
[#14]: https://github.com/Workiva/over_react/pull/14
[#15]: https://github.com/Workiva/over_react/pull/15
[#16]: https://github.com/Workiva/over_react/pull/16
[#17]: https://github.com/Workiva/over_react/pull/17
[#18]: https://github.com/Workiva/over_react/pull/18
[#19]: https://github.com/Workiva/over_react/pull/19
[#20]: https://github.com/Workiva/over_react/pull/20
[#21]: https://github.com/Workiva/over_react/pull/21
[#22]: https://github.com/Workiva/over_react/pull/22
[#23]: https://github.com/Workiva/over_react/pull/23
[#24]: https://github.com/Workiva/over_react/pull/24
[#25]: https://github.com/Workiva/over_react/pull/25
[#26]: https://github.com/Workiva/over_react/pull/26
[#27]: https://github.com/Workiva/over_react/pull/27
[#28]: https://github.com/Workiva/over_react/pull/28
[#29]: https://github.com/Workiva/over_react/pull/29
[#30]: https://github.com/Workiva/over_react/pull/30
[#31]: https://github.com/Workiva/over_react/pull/31
[#32]: https://github.com/Workiva/over_react/pull/32
[#33]: https://github.com/Workiva/over_react/pull/33
[#34]: https://github.com/Workiva/over_react/pull/34
[#35]: https://github.com/Workiva/over_react/pull/35
[#36]: https://github.com/Workiva/over_react/pull/36
[#37]: https://github.com/Workiva/over_react/pull/37
[#38]: https://github.com/Workiva/over_react/pull/38
[#39]: https://github.com/Workiva/over_react/pull/39
[#40]: https://github.com/Workiva/over_react/pull/40
[#41]: https://github.com/Workiva/over_react/pull/41
[#42]: https://github.com/Workiva/over_react/pull/42
[#43]: https://github.com/Workiva/over_react/pull/43
[#44]: https://github.com/Workiva/over_react/pull/44
[#45]: https://github.com/Workiva/over_react/pull/45
[#46]: https://github.com/Workiva/over_react/pull/46
[#47]: https://github.com/Workiva/over_react/pull/47
[#48]: https://github.com/Workiva/over_react/pull/48
[#49]: https://github.com/Workiva/over_react/pull/49
[#50]: https://github.com/Workiva/over_react/pull/50
[#51]: https://github.com/Workiva/over_react/pull/51
[#52]: https://github.com/Workiva/over_react/pull/52
[#53]: https://github.com/Workiva/over_react/pull/53
[#54]: https://github.com/Workiva/over_react/pull/54
[#55]: https://github.com/Workiva/over_react/pull/55
[#56]: https://github.com/Workiva/over_react/pull/56
[#57]: https://github.com/Workiva/over_react/pull/57
[#58]: https://github.com/Workiva/over_react/pull/58
[#59]: https://github.com/Workiva/over_react/pull/59
[#60]: https://github.com/Workiva/over_react/pull/60
[#61]: https://github.com/Workiva/over_react/pull/61
[#62]: https://github.com/Workiva/over_react/pull/62
[#63]: https://github.com/Workiva/over_react/pull/63
[#64]: https://github.com/Workiva/over_react/pull/64
[#65]: https://github.com/Workiva/over_react/pull/65
[#66]: https://github.com/Workiva/over_react/pull/66
[#67]: https://github.com/Workiva/over_react/pull/67
[#68]: https://github.com/Workiva/over_react/pull/68
[#69]: https://github.com/Workiva/over_react/pull/69
[#70]: https://github.com/Workiva/over_react/pull/70
[#71]: https://github.com/Workiva/over_react/pull/71
[#72]: https://github.com/Workiva/over_react/pull/72
[#73]: https://github.com/Workiva/over_react/pull/73
[#74]: https://github.com/Workiva/over_react/pull/74
[#75]: https://github.com/Workiva/over_react/pull/75
[#76]: https://github.com/Workiva/over_react/pull/76
[#77]: https://github.com/Workiva/over_react/pull/77
[#78]: https://github.com/Workiva/over_react/pull/78
[#79]: https://github.com/Workiva/over_react/pull/79
[#80]: https://github.com/Workiva/over_react/pull/80
[#81]: https://github.com/Workiva/over_react/pull/81
[#82]: https://github.com/Workiva/over_react/pull/82
[#83]: https://github.com/Workiva/over_react/pull/83
[#84]: https://github.com/Workiva/over_react/pull/84
[#85]: https://github.com/Workiva/over_react/pull/85
[#86]: https://github.com/Workiva/over_react/pull/86
[#87]: https://github.com/Workiva/over_react/pull/87
[#88]: https://github.com/Workiva/over_react/pull/88
[#89]: https://github.com/Workiva/over_react/pull/89
[#90]: https://github.com/Workiva/over_react/pull/90
[#91]: https://github.com/Workiva/over_react/pull/91
[#92]: https://github.com/Workiva/over_react/pull/92
[#93]: https://github.com/Workiva/over_react/pull/93
[#94]: https://github.com/Workiva/over_react/pull/94
[#95]: https://github.com/Workiva/over_react/pull/95
[#96]: https://github.com/Workiva/over_react/pull/96
[#97]: https://github.com/Workiva/over_react/pull/97
[#98]: https://github.com/Workiva/over_react/pull/98
[#99]: https://github.com/Workiva/over_react/pull/99
[#100]: https://github.com/Workiva/over_react/pull/100
[#101]: https://github.com/Workiva/over_react/pull/101
[#102]: https://github.com/Workiva/over_react/pull/102
[#103]: https://github.com/Workiva/over_react/pull/103
[#104]: https://github.com/Workiva/over_react/pull/104
[#105]: https://github.com/Workiva/over_react/pull/105
[#106]: https://github.com/Workiva/over_react/pull/106
[#107]: https://github.com/Workiva/over_react/pull/107
[#108]: https://github.com/Workiva/over_react/pull/108
[#109]: https://github.com/Workiva/over_react/pull/109
[#110]: https://github.com/Workiva/over_react/pull/110
[#111]: https://github.com/Workiva/over_react/pull/111
[#112]: https://github.com/Workiva/over_react/pull/112
[#113]: https://github.com/Workiva/over_react/pull/113
[#114]: https://github.com/Workiva/over_react/pull/114
[#115]: https://github.com/Workiva/over_react/pull/115
[#116]: https://github.com/Workiva/over_react/pull/116
[#117]: https://github.com/Workiva/over_react/pull/117
[#118]: https://github.com/Workiva/over_react/pull/118
[#119]: https://github.com/Workiva/over_react/pull/119
[#120]: https://github.com/Workiva/over_react/pull/120
[#121]: https://github.com/Workiva/over_react/pull/121
[#122]: https://github.com/Workiva/over_react/pull/122
[#123]: https://github.com/Workiva/over_react/pull/123
[#124]: https://github.com/Workiva/over_react/pull/124
[#125]: https://github.com/Workiva/over_react/pull/125
[#126]: https://github.com/Workiva/over_react/pull/126
[#127]: https://github.com/Workiva/over_react/pull/127
[#128]: https://github.com/Workiva/over_react/pull/128
[#129]: https://github.com/Workiva/over_react/pull/129
[#130]: https://github.com/Workiva/over_react/pull/130
[#131]: https://github.com/Workiva/over_react/pull/131
[#132]: https://github.com/Workiva/over_react/pull/132
[#133]: https://github.com/Workiva/over_react/pull/133
[#134]: https://github.com/Workiva/over_react/pull/134
[#135]: https://github.com/Workiva/over_react/pull/135
[#136]: https://github.com/Workiva/over_react/pull/136
[#137]: https://github.com/Workiva/over_react/pull/137
[#138]: https://github.com/Workiva/over_react/pull/138
[#139]: https://github.com/Workiva/over_react/pull/139
[#140]: https://github.com/Workiva/over_react/pull/140
[#141]: https://github.com/Workiva/over_react/pull/141
[#142]: https://github.com/Workiva/over_react/pull/142
[#143]: https://github.com/Workiva/over_react/pull/143
[#144]: https://github.com/Workiva/over_react/pull/144
[#145]: https://github.com/Workiva/over_react/pull/145
[#146]: https://github.com/Workiva/over_react/pull/146
[#147]: https://github.com/Workiva/over_react/pull/147
[#148]: https://github.com/Workiva/over_react/pull/148
[#149]: https://github.com/Workiva/over_react/pull/149
[#150]: https://github.com/Workiva/over_react/pull/150
[#151]: https://github.com/Workiva/over_react/pull/151
[#152]: https://github.com/Workiva/over_react/pull/152
[#153]: https://github.com/Workiva/over_react/pull/153
[#154]: https://github.com/Workiva/over_react/pull/154
[#155]: https://github.com/Workiva/over_react/pull/155
[#156]: https://github.com/Workiva/over_react/pull/156
[#157]: https://github.com/Workiva/over_react/pull/157
[#158]: https://github.com/Workiva/over_react/pull/158
[#159]: https://github.com/Workiva/over_react/pull/159
[#160]: https://github.com/Workiva/over_react/pull/160
[#161]: https://github.com/Workiva/over_react/pull/161
[#162]: https://github.com/Workiva/over_react/pull/162
[#163]: https://github.com/Workiva/over_react/pull/163
[#164]: https://github.com/Workiva/over_react/pull/164
[#165]: https://github.com/Workiva/over_react/pull/165
[#166]: https://github.com/Workiva/over_react/pull/166
[#167]: https://github.com/Workiva/over_react/pull/167
[#168]: https://github.com/Workiva/over_react/pull/168
[#169]: https://github.com/Workiva/over_react/pull/169
[#170]: https://github.com/Workiva/over_react/pull/170
[#171]: https://github.com/Workiva/over_react/pull/171
[#172]: https://github.com/Workiva/over_react/pull/172
[#173]: https://github.com/Workiva/over_react/pull/173
[#174]: https://github.com/Workiva/over_react/pull/174
[#175]: https://github.com/Workiva/over_react/pull/175
[#176]: https://github.com/Workiva/over_react/pull/176
[#177]: https://github.com/Workiva/over_react/pull/177
[#178]: https://github.com/Workiva/over_react/pull/178
[#179]: https://github.com/Workiva/over_react/pull/179
[#180]: https://github.com/Workiva/over_react/pull/180
[#181]: https://github.com/Workiva/over_react/pull/181
[#182]: https://github.com/Workiva/over_react/pull/182
[#183]: https://github.com/Workiva/over_react/pull/183
[#184]: https://github.com/Workiva/over_react/pull/184
[#185]: https://github.com/Workiva/over_react/pull/185
[#186]: https://github.com/Workiva/over_react/pull/186
[#187]: https://github.com/Workiva/over_react/pull/187
[#188]: https://github.com/Workiva/over_react/pull/188
[#189]: https://github.com/Workiva/over_react/pull/189
[#190]: https://github.com/Workiva/over_react/pull/190
[#191]: https://github.com/Workiva/over_react/pull/191
[#192]: https://github.com/Workiva/over_react/pull/192
[#193]: https://github.com/Workiva/over_react/pull/193
[#194]: https://github.com/Workiva/over_react/pull/194
[#195]: https://github.com/Workiva/over_react/pull/195
[#196]: https://github.com/Workiva/over_react/pull/196
[#197]: https://github.com/Workiva/over_react/pull/197
[#198]: https://github.com/Workiva/over_react/pull/198
[#199]: https://github.com/Workiva/over_react/pull/199
[#200]: https://github.com/Workiva/over_react/pull/200
[#201]: https://github.com/Workiva/over_react/pull/201
[#202]: https://github.com/Workiva/over_react/pull/202
[#203]: https://github.com/Workiva/over_react/pull/203
[#204]: https://github.com/Workiva/over_react/pull/204
[#205]: https://github.com/Workiva/over_react/pull/205
[#206]: https://github.com/Workiva/over_react/pull/206
[#207]: https://github.com/Workiva/over_react/pull/207
[#208]: https://github.com/Workiva/over_react/pull/208
[#209]: https://github.com/Workiva/over_react/pull/209
[#210]: https://github.com/Workiva/over_react/pull/210
[#211]: https://github.com/Workiva/over_react/pull/211
[#212]: https://github.com/Workiva/over_react/pull/212
[#213]: https://github.com/Workiva/over_react/pull/213
[#214]: https://github.com/Workiva/over_react/pull/214
[#215]: https://github.com/Workiva/over_react/pull/215
[#216]: https://github.com/Workiva/over_react/pull/216
[#217]: https://github.com/Workiva/over_react/pull/217
[#218]: https://github.com/Workiva/over_react/pull/218
[#219]: https://github.com/Workiva/over_react/pull/219
[#220]: https://github.com/Workiva/over_react/pull/220
[#221]: https://github.com/Workiva/over_react/pull/221
[#222]: https://github.com/Workiva/over_react/pull/222
[#223]: https://github.com/Workiva/over_react/pull/223
[#224]: https://github.com/Workiva/over_react/pull/224
[#225]: https://github.com/Workiva/over_react/pull/225
[#226]: https://github.com/Workiva/over_react/pull/226
[#227]: https://github.com/Workiva/over_react/pull/227
[#228]: https://github.com/Workiva/over_react/pull/228
[#229]: https://github.com/Workiva/over_react/pull/229
[#230]: https://github.com/Workiva/over_react/pull/230
[#231]: https://github.com/Workiva/over_react/pull/231
[#232]: https://github.com/Workiva/over_react/pull/232
[#233]: https://github.com/Workiva/over_react/pull/233
[#234]: https://github.com/Workiva/over_react/pull/234
[#235]: https://github.com/Workiva/over_react/pull/235
[#236]: https://github.com/Workiva/over_react/pull/236
[#237]: https://github.com/Workiva/over_react/pull/237
[#238]: https://github.com/Workiva/over_react/pull/238
[#239]: https://github.com/Workiva/over_react/pull/239
[#240]: https://github.com/Workiva/over_react/pull/240
[#241]: https://github.com/Workiva/over_react/pull/241
[#242]: https://github.com/Workiva/over_react/pull/242
[#243]: https://github.com/Workiva/over_react/pull/243
[#244]: https://github.com/Workiva/over_react/pull/244
[#245]: https://github.com/Workiva/over_react/pull/245
[#246]: https://github.com/Workiva/over_react/pull/246
[#247]: https://github.com/Workiva/over_react/pull/247
[#248]: https://github.com/Workiva/over_react/pull/248
[#249]: https://github.com/Workiva/over_react/pull/249
[#250]: https://github.com/Workiva/over_react/pull/250
[#251]: https://github.com/Workiva/over_react/pull/251
[#252]: https://github.com/Workiva/over_react/pull/252
[#253]: https://github.com/Workiva/over_react/pull/253
[#254]: https://github.com/Workiva/over_react/pull/254
[#255]: https://github.com/Workiva/over_react/pull/255
[#256]: https://github.com/Workiva/over_react/pull/256
[#257]: https://github.com/Workiva/over_react/pull/257
[#258]: https://github.com/Workiva/over_react/pull/258
[#259]: https://github.com/Workiva/over_react/pull/259
[#260]: https://github.com/Workiva/over_react/pull/260
[#261]: https://github.com/Workiva/over_react/pull/261
[#262]: https://github.com/Workiva/over_react/pull/262
[#263]: https://github.com/Workiva/over_react/pull/263
[#264]: https://github.com/Workiva/over_react/pull/264
[#265]: https://github.com/Workiva/over_react/pull/265
[#266]: https://github.com/Workiva/over_react/pull/266
[#267]: https://github.com/Workiva/over_react/pull/267
[#268]: https://github.com/Workiva/over_react/pull/268
[#269]: https://github.com/Workiva/over_react/pull/269
[#270]: https://github.com/Workiva/over_react/pull/270
[#271]: https://github.com/Workiva/over_react/pull/271
[#272]: https://github.com/Workiva/over_react/pull/272
[#273]: https://github.com/Workiva/over_react/pull/273
[#274]: https://github.com/Workiva/over_react/pull/274
[#275]: https://github.com/Workiva/over_react/pull/275
[#276]: https://github.com/Workiva/over_react/pull/276
[#277]: https://github.com/Workiva/over_react/pull/277
[#278]: https://github.com/Workiva/over_react/pull/278
[#279]: https://github.com/Workiva/over_react/pull/279
[#280]: https://github.com/Workiva/over_react/pull/280
[#281]: https://github.com/Workiva/over_react/pull/281
[#282]: https://github.com/Workiva/over_react/pull/282
[#283]: https://github.com/Workiva/over_react/pull/283
[#284]: https://github.com/Workiva/over_react/pull/284
[#285]: https://github.com/Workiva/over_react/pull/285
[#286]: https://github.com/Workiva/over_react/pull/286
[#287]: https://github.com/Workiva/over_react/pull/287
[#288]: https://github.com/Workiva/over_react/pull/288
[#289]: https://github.com/Workiva/over_react/pull/289
[#290]: https://github.com/Workiva/over_react/pull/290
[#291]: https://github.com/Workiva/over_react/pull/291
[#292]: https://github.com/Workiva/over_react/pull/292
[#293]: https://github.com/Workiva/over_react/pull/293
[#294]: https://github.com/Workiva/over_react/pull/294
[#295]: https://github.com/Workiva/over_react/pull/295
[#296]: https://github.com/Workiva/over_react/pull/296
[#297]: https://github.com/Workiva/over_react/pull/297
[#298]: https://github.com/Workiva/over_react/pull/298
[#299]: https://github.com/Workiva/over_react/pull/299
[#300]: https://github.com/Workiva/over_react/pull/300
[#301]: https://github.com/Workiva/over_react/pull/301
[#302]: https://github.com/Workiva/over_react/pull/302
[#303]: https://github.com/Workiva/over_react/pull/303
[#304]: https://github.com/Workiva/over_react/pull/304
[#305]: https://github.com/Workiva/over_react/pull/305
[#306]: https://github.com/Workiva/over_react/pull/306
[#307]: https://github.com/Workiva/over_react/pull/307
[#308]: https://github.com/Workiva/over_react/pull/308
[#309]: https://github.com/Workiva/over_react/pull/309
[#310]: https://github.com/Workiva/over_react/pull/310
[#311]: https://github.com/Workiva/over_react/pull/311
[#312]: https://github.com/Workiva/over_react/pull/312
[#313]: https://github.com/Workiva/over_react/pull/313
[#314]: https://github.com/Workiva/over_react/pull/314
[#315]: https://github.com/Workiva/over_react/pull/315
[#316]: https://github.com/Workiva/over_react/pull/316
[#317]: https://github.com/Workiva/over_react/pull/317
[#318]: https://github.com/Workiva/over_react/pull/318
[#319]: https://github.com/Workiva/over_react/pull/319
[#320]: https://github.com/Workiva/over_react/pull/320
[#321]: https://github.com/Workiva/over_react/pull/321
[#322]: https://github.com/Workiva/over_react/pull/322
[#323]: https://github.com/Workiva/over_react/pull/323
[#324]: https://github.com/Workiva/over_react/pull/324
[#325]: https://github.com/Workiva/over_react/pull/325
[#326]: https://github.com/Workiva/over_react/pull/326
[#327]: https://github.com/Workiva/over_react/pull/327
[#328]: https://github.com/Workiva/over_react/pull/328
[#329]: https://github.com/Workiva/over_react/pull/329
[#330]: https://github.com/Workiva/over_react/pull/330
[#331]: https://github.com/Workiva/over_react/pull/331
[#332]: https://github.com/Workiva/over_react/pull/332
[#333]: https://github.com/Workiva/over_react/pull/333
[#334]: https://github.com/Workiva/over_react/pull/334
[#335]: https://github.com/Workiva/over_react/pull/335
[#336]: https://github.com/Workiva/over_react/pull/336
[#337]: https://github.com/Workiva/over_react/pull/337
[#338]: https://github.com/Workiva/over_react/pull/338
[#339]: https://github.com/Workiva/over_react/pull/339
[#340]: https://github.com/Workiva/over_react/pull/340
[#341]: https://github.com/Workiva/over_react/pull/341
[#342]: https://github.com/Workiva/over_react/pull/342
[#343]: https://github.com/Workiva/over_react/pull/343
[#344]: https://github.com/Workiva/over_react/pull/344
[#345]: https://github.com/Workiva/over_react/pull/345
[#346]: https://github.com/Workiva/over_react/pull/346
[#347]: https://github.com/Workiva/over_react/pull/347
[#348]: https://github.com/Workiva/over_react/pull/348
[#349]: https://github.com/Workiva/over_react/pull/349
[#350]: https://github.com/Workiva/over_react/pull/350
[#351]: https://github.com/Workiva/over_react/pull/351
[#352]: https://github.com/Workiva/over_react/pull/352
[#353]: https://github.com/Workiva/over_react/pull/353
[#354]: https://github.com/Workiva/over_react/pull/354
[#355]: https://github.com/Workiva/over_react/pull/355
[#356]: https://github.com/Workiva/over_react/pull/356
[#357]: https://github.com/Workiva/over_react/pull/357
[#358]: https://github.com/Workiva/over_react/pull/358
[#359]: https://github.com/Workiva/over_react/pull/359
[#360]: https://github.com/Workiva/over_react/pull/360
[#361]: https://github.com/Workiva/over_react/pull/361
[#362]: https://github.com/Workiva/over_react/pull/362
[#363]: https://github.com/Workiva/over_react/pull/363
[#364]: https://github.com/Workiva/over_react/pull/364
[#365]: https://github.com/Workiva/over_react/pull/365
[#366]: https://github.com/Workiva/over_react/pull/366
[#367]: https://github.com/Workiva/over_react/pull/367
[#368]: https://github.com/Workiva/over_react/pull/368
[#369]: https://github.com/Workiva/over_react/pull/369
[#370]: https://github.com/Workiva/over_react/pull/370
[#371]: https://github.com/Workiva/over_react/pull/371
[#372]: https://github.com/Workiva/over_react/pull/372
[#373]: https://github.com/Workiva/over_react/pull/373
[#374]: https://github.com/Workiva/over_react/pull/374
[#375]: https://github.com/Workiva/over_react/pull/375
[#376]: https://github.com/Workiva/over_react/pull/376
[#377]: https://github.com/Workiva/over_react/pull/377
[#378]: https://github.com/Workiva/over_react/pull/378
[#379]: https://github.com/Workiva/over_react/pull/379
[#380]: https://github.com/Workiva/over_react/pull/380
[#381]: https://github.com/Workiva/over_react/pull/381
[#382]: https://github.com/Workiva/over_react/pull/382
[#383]: https://github.com/Workiva/over_react/pull/383
[#384]: https://github.com/Workiva/over_react/pull/384
[#385]: https://github.com/Workiva/over_react/pull/385
[#386]: https://github.com/Workiva/over_react/pull/386
[#387]: https://github.com/Workiva/over_react/pull/387
[#388]: https://github.com/Workiva/over_react/pull/388
[#389]: https://github.com/Workiva/over_react/pull/389
[#390]: https://github.com/Workiva/over_react/pull/390
[#391]: https://github.com/Workiva/over_react/pull/391
[#392]: https://github.com/Workiva/over_react/pull/392
[#393]: https://github.com/Workiva/over_react/pull/393
[#394]: https://github.com/Workiva/over_react/pull/394
[#395]: https://github.com/Workiva/over_react/pull/395
[#396]: https://github.com/Workiva/over_react/pull/396
[#397]: https://github.com/Workiva/over_react/pull/397
[#398]: https://github.com/Workiva/over_react/pull/398
[#399]: https://github.com/Workiva/over_react/pull/399
[#400]: https://github.com/Workiva/over_react/pull/400
[#401]: https://github.com/Workiva/over_react/pull/401
[#402]: https://github.com/Workiva/over_react/pull/402
[#403]: https://github.com/Workiva/over_react/pull/403
[#404]: https://github.com/Workiva/over_react/pull/404
[#405]: https://github.com/Workiva/over_react/pull/405
[#406]: https://github.com/Workiva/over_react/pull/406
[#407]: https://github.com/Workiva/over_react/pull/407
[#408]: https://github.com/Workiva/over_react/pull/408
[#409]: https://github.com/Workiva/over_react/pull/409
[#410]: https://github.com/Workiva/over_react/pull/410
[#411]: https://github.com/Workiva/over_react/pull/411
[#412]: https://github.com/Workiva/over_react/pull/412
[#413]: https://github.com/Workiva/over_react/pull/413
[#414]: https://github.com/Workiva/over_react/pull/414
[#415]: https://github.com/Workiva/over_react/pull/415
[#416]: https://github.com/Workiva/over_react/pull/416
[#417]: https://github.com/Workiva/over_react/pull/417
[#418]: https://github.com/Workiva/over_react/pull/418
[#419]: https://github.com/Workiva/over_react/pull/419
[#420]: https://github.com/Workiva/over_react/pull/420
[#421]: https://github.com/Workiva/over_react/pull/421
[#422]: https://github.com/Workiva/over_react/pull/422
[#423]: https://github.com/Workiva/over_react/pull/423
[#424]: https://github.com/Workiva/over_react/pull/424
[#425]: https://github.com/Workiva/over_react/pull/425
[#426]: https://github.com/Workiva/over_react/pull/426
[#427]: https://github.com/Workiva/over_react/pull/427
[#428]: https://github.com/Workiva/over_react/pull/428
[#429]: https://github.com/Workiva/over_react/pull/429
[#430]: https://github.com/Workiva/over_react/pull/430
[#431]: https://github.com/Workiva/over_react/pull/431
[#432]: https://github.com/Workiva/over_react/pull/432
[#433]: https://github.com/Workiva/over_react/pull/433
[#434]: https://github.com/Workiva/over_react/pull/434
[#435]: https://github.com/Workiva/over_react/pull/435
[#436]: https://github.com/Workiva/over_react/pull/436
[#437]: https://github.com/Workiva/over_react/pull/437
[#438]: https://github.com/Workiva/over_react/pull/438
[#439]: https://github.com/Workiva/over_react/pull/439
[#440]: https://github.com/Workiva/over_react/pull/440
[#441]: https://github.com/Workiva/over_react/pull/441
[#442]: https://github.com/Workiva/over_react/pull/442
[#443]: https://github.com/Workiva/over_react/pull/443
[#444]: https://github.com/Workiva/over_react/pull/444
[#445]: https://github.com/Workiva/over_react/pull/445
[#446]: https://github.com/Workiva/over_react/pull/446
[#447]: https://github.com/Workiva/over_react/pull/447
[#448]: https://github.com/Workiva/over_react/pull/448
[#449]: https://github.com/Workiva/over_react/pull/449
[#450]: https://github.com/Workiva/over_react/pull/450
[#451]: https://github.com/Workiva/over_react/pull/451
[#452]: https://github.com/Workiva/over_react/pull/452
[#453]: https://github.com/Workiva/over_react/pull/453
[#454]: https://github.com/Workiva/over_react/pull/454
[#455]: https://github.com/Workiva/over_react/pull/455
[#456]: https://github.com/Workiva/over_react/pull/456
[#457]: https://github.com/Workiva/over_react/pull/457
[#458]: https://github.com/Workiva/over_react/pull/458
[#459]: https://github.com/Workiva/over_react/pull/459
[#460]: https://github.com/Workiva/over_react/pull/460
[#461]: https://github.com/Workiva/over_react/pull/461
[#462]: https://github.com/Workiva/over_react/pull/462
[#463]: https://github.com/Workiva/over_react/pull/463
[#464]: https://github.com/Workiva/over_react/pull/464
[#465]: https://github.com/Workiva/over_react/pull/465
[#466]: https://github.com/Workiva/over_react/pull/466
[#467]: https://github.com/Workiva/over_react/pull/467
[#468]: https://github.com/Workiva/over_react/pull/468
[#469]: https://github.com/Workiva/over_react/pull/469
[#470]: https://github.com/Workiva/over_react/pull/470
[#471]: https://github.com/Workiva/over_react/pull/471
[#472]: https://github.com/Workiva/over_react/pull/472
[#473]: https://github.com/Workiva/over_react/pull/473
[#474]: https://github.com/Workiva/over_react/pull/474
[#475]: https://github.com/Workiva/over_react/pull/475
[#476]: https://github.com/Workiva/over_react/pull/476
[#477]: https://github.com/Workiva/over_react/pull/477
[#478]: https://github.com/Workiva/over_react/pull/478
[#479]: https://github.com/Workiva/over_react/pull/479
[#480]: https://github.com/Workiva/over_react/pull/480
[#481]: https://github.com/Workiva/over_react/pull/481
[#482]: https://github.com/Workiva/over_react/pull/482
[#483]: https://github.com/Workiva/over_react/pull/483
[#484]: https://github.com/Workiva/over_react/pull/484
[#485]: https://github.com/Workiva/over_react/pull/485
[#486]: https://github.com/Workiva/over_react/pull/486
[#487]: https://github.com/Workiva/over_react/pull/487
[#488]: https://github.com/Workiva/over_react/pull/488
[#489]: https://github.com/Workiva/over_react/pull/489
[#490]: https://github.com/Workiva/over_react/pull/490
[#491]: https://github.com/Workiva/over_react/pull/491
[#492]: https://github.com/Workiva/over_react/pull/492
[#493]: https://github.com/Workiva/over_react/pull/493
[#494]: https://github.com/Workiva/over_react/pull/494
[#495]: https://github.com/Workiva/over_react/pull/495
[#496]: https://github.com/Workiva/over_react/pull/496
[#497]: https://github.com/Workiva/over_react/pull/497
[#498]: https://github.com/Workiva/over_react/pull/498
[#499]: https://github.com/Workiva/over_react/pull/499
[#500]: https://github.com/Workiva/over_react/pull/500
[#501]: https://github.com/Workiva/over_react/pull/501
[#502]: https://github.com/Workiva/over_react/pull/502
[#503]: https://github.com/Workiva/over_react/pull/503
[#504]: https://github.com/Workiva/over_react/pull/504
[#505]: https://github.com/Workiva/over_react/pull/505
[#506]: https://github.com/Workiva/over_react/pull/506
[#507]: https://github.com/Workiva/over_react/pull/507
[#508]: https://github.com/Workiva/over_react/pull/508
[#509]: https://github.com/Workiva/over_react/pull/509
[#510]: https://github.com/Workiva/over_react/pull/510
[#511]: https://github.com/Workiva/over_react/pull/511
[#512]: https://github.com/Workiva/over_react/pull/512
[#513]: https://github.com/Workiva/over_react/pull/513
[#514]: https://github.com/Workiva/over_react/pull/514
[#515]: https://github.com/Workiva/over_react/pull/515
[#516]: https://github.com/Workiva/over_react/pull/516
[#517]: https://github.com/Workiva/over_react/pull/517
[#518]: https://github.com/Workiva/over_react/pull/518
[#519]: https://github.com/Workiva/over_react/pull/519
[#520]: https://github.com/Workiva/over_react/pull/520
[#521]: https://github.com/Workiva/over_react/pull/521
[#522]: https://github.com/Workiva/over_react/pull/522
[#523]: https://github.com/Workiva/over_react/pull/523
[#524]: https://github.com/Workiva/over_react/pull/524
[#525]: https://github.com/Workiva/over_react/pull/525
[#526]: https://github.com/Workiva/over_react/pull/526
[#527]: https://github.com/Workiva/over_react/pull/527
[#528]: https://github.com/Workiva/over_react/pull/528
[#529]: https://github.com/Workiva/over_react/pull/529
[#530]: https://github.com/Workiva/over_react/pull/530
[#531]: https://github.com/Workiva/over_react/pull/531
[#532]: https://github.com/Workiva/over_react/pull/532
[#533]: https://github.com/Workiva/over_react/pull/533
[#534]: https://github.com/Workiva/over_react/pull/534
[#535]: https://github.com/Workiva/over_react/pull/535
[#536]: https://github.com/Workiva/over_react/pull/536
[#537]: https://github.com/Workiva/over_react/pull/537
[#538]: https://github.com/Workiva/over_react/pull/538
[#539]: https://github.com/Workiva/over_react/pull/539
[#540]: https://github.com/Workiva/over_react/pull/540
[#541]: https://github.com/Workiva/over_react/pull/541
[#542]: https://github.com/Workiva/over_react/pull/542
[#543]: https://github.com/Workiva/over_react/pull/543
[#544]: https://github.com/Workiva/over_react/pull/544
[#545]: https://github.com/Workiva/over_react/pull/545
[#546]: https://github.com/Workiva/over_react/pull/546
[#547]: https://github.com/Workiva/over_react/pull/547
[#548]: https://github.com/Workiva/over_react/pull/548
[#549]: https://github.com/Workiva/over_react/pull/549
[#550]: https://github.com/Workiva/over_react/pull/550
[#551]: https://github.com/Workiva/over_react/pull/551
[#552]: https://github.com/Workiva/over_react/pull/552
[#553]: https://github.com/Workiva/over_react/pull/553
[#554]: https://github.com/Workiva/over_react/pull/554
[#555]: https://github.com/Workiva/over_react/pull/555
[#556]: https://github.com/Workiva/over_react/pull/556
[#557]: https://github.com/Workiva/over_react/pull/557
[#558]: https://github.com/Workiva/over_react/pull/558
[#559]: https://github.com/Workiva/over_react/pull/559
[#560]: https://github.com/Workiva/over_react/pull/560
[#561]: https://github.com/Workiva/over_react/pull/561
[#562]: https://github.com/Workiva/over_react/pull/562
[#563]: https://github.com/Workiva/over_react/pull/563
[#564]: https://github.com/Workiva/over_react/pull/564
[#565]: https://github.com/Workiva/over_react/pull/565
[#566]: https://github.com/Workiva/over_react/pull/566
[#567]: https://github.com/Workiva/over_react/pull/567
[#568]: https://github.com/Workiva/over_react/pull/568
[#569]: https://github.com/Workiva/over_react/pull/569
[#570]: https://github.com/Workiva/over_react/pull/570
[#571]: https://github.com/Workiva/over_react/pull/571
[#572]: https://github.com/Workiva/over_react/pull/572
[#573]: https://github.com/Workiva/over_react/pull/573
[#574]: https://github.com/Workiva/over_react/pull/574
[#575]: https://github.com/Workiva/over_react/pull/575
[#576]: https://github.com/Workiva/over_react/pull/576
[#577]: https://github.com/Workiva/over_react/pull/577
[#578]: https://github.com/Workiva/over_react/pull/578
[#579]: https://github.com/Workiva/over_react/pull/579
[#580]: https://github.com/Workiva/over_react/pull/580
[#581]: https://github.com/Workiva/over_react/pull/581
[#582]: https://github.com/Workiva/over_react/pull/582
[#583]: https://github.com/Workiva/over_react/pull/583
[#584]: https://github.com/Workiva/over_react/pull/584
[#585]: https://github.com/Workiva/over_react/pull/585
[#586]: https://github.com/Workiva/over_react/pull/586
[#587]: https://github.com/Workiva/over_react/pull/587
[#588]: https://github.com/Workiva/over_react/pull/588
[#589]: https://github.com/Workiva/over_react/pull/589
[#590]: https://github.com/Workiva/over_react/pull/590
[#591]: https://github.com/Workiva/over_react/pull/591
[#592]: https://github.com/Workiva/over_react/pull/592
[#593]: https://github.com/Workiva/over_react/pull/593
[#594]: https://github.com/Workiva/over_react/pull/594
[#595]: https://github.com/Workiva/over_react/pull/595
[#596]: https://github.com/Workiva/over_react/pull/596
[#597]: https://github.com/Workiva/over_react/pull/597
[#598]: https://github.com/Workiva/over_react/pull/598
[#599]: https://github.com/Workiva/over_react/pull/599
[#600]: https://github.com/Workiva/over_react/pull/600
[#601]: https://github.com/Workiva/over_react/pull/601
[#602]: https://github.com/Workiva/over_react/pull/602
[#603]: https://github.com/Workiva/over_react/pull/603
[#604]: https://github.com/Workiva/over_react/pull/604
[#605]: https://github.com/Workiva/over_react/pull/605
[#606]: https://github.com/Workiva/over_react/pull/606
[#607]: https://github.com/Workiva/over_react/pull/607
[#608]: https://github.com/Workiva/over_react/pull/608
[#609]: https://github.com/Workiva/over_react/pull/609
[#610]: https://github.com/Workiva/over_react/pull/610
[#611]: https://github.com/Workiva/over_react/pull/611
[#612]: https://github.com/Workiva/over_react/pull/612
[#613]: https://github.com/Workiva/over_react/pull/613
[#614]: https://github.com/Workiva/over_react/pull/614
[#615]: https://github.com/Workiva/over_react/pull/615
[#616]: https://github.com/Workiva/over_react/pull/616
[#617]: https://github.com/Workiva/over_react/pull/617
[#618]: https://github.com/Workiva/over_react/pull/618
[#619]: https://github.com/Workiva/over_react/pull/619
[#620]: https://github.com/Workiva/over_react/pull/620
[#621]: https://github.com/Workiva/over_react/pull/621
[#622]: https://github.com/Workiva/over_react/pull/622
[#623]: https://github.com/Workiva/over_react/pull/623
[#624]: https://github.com/Workiva/over_react/pull/624
[#625]: https://github.com/Workiva/over_react/pull/625
[#626]: https://github.com/Workiva/over_react/pull/626
[#627]: https://github.com/Workiva/over_react/pull/627
[#628]: https://github.com/Workiva/over_react/pull/628
[#629]: https://github.com/Workiva/over_react/pull/629
[#630]: https://github.com/Workiva/over_react/pull/630
[#631]: https://github.com/Workiva/over_react/pull/631
[#632]: https://github.com/Workiva/over_react/pull/632
[#633]: https://github.com/Workiva/over_react/pull/633
[#634]: https://github.com/Workiva/over_react/pull/634
[#635]: https://github.com/Workiva/over_react/pull/635
[#636]: https://github.com/Workiva/over_react/pull/636
[#637]: https://github.com/Workiva/over_react/pull/637
[#638]: https://github.com/Workiva/over_react/pull/638
[#639]: https://github.com/Workiva/over_react/pull/639
[#640]: https://github.com/Workiva/over_react/pull/640
[#641]: https://github.com/Workiva/over_react/pull/641
[#642]: https://github.com/Workiva/over_react/pull/642
[#643]: https://github.com/Workiva/over_react/pull/643
[#644]: https://github.com/Workiva/over_react/pull/644
[#645]: https://github.com/Workiva/over_react/pull/645
[#646]: https://github.com/Workiva/over_react/pull/646
[#647]: https://github.com/Workiva/over_react/pull/647
[#648]: https://github.com/Workiva/over_react/pull/648
[#649]: https://github.com/Workiva/over_react/pull/649
[#650]: https://github.com/Workiva/over_react/pull/650
[#651]: https://github.com/Workiva/over_react/pull/651
[#652]: https://github.com/Workiva/over_react/pull/652
[#653]: https://github.com/Workiva/over_react/pull/653
[#654]: https://github.com/Workiva/over_react/pull/654
[#655]: https://github.com/Workiva/over_react/pull/655
[#656]: https://github.com/Workiva/over_react/pull/656
[#657]: https://github.com/Workiva/over_react/pull/657
[#658]: https://github.com/Workiva/over_react/pull/658
[#659]: https://github.com/Workiva/over_react/pull/659
[#660]: https://github.com/Workiva/over_react/pull/660
[#661]: https://github.com/Workiva/over_react/pull/661
[#662]: https://github.com/Workiva/over_react/pull/662
[#663]: https://github.com/Workiva/over_react/pull/663
[#664]: https://github.com/Workiva/over_react/pull/664
[#665]: https://github.com/Workiva/over_react/pull/665
[#666]: https://github.com/Workiva/over_react/pull/666
[#667]: https://github.com/Workiva/over_react/pull/667
[#668]: https://github.com/Workiva/over_react/pull/668
[#669]: https://github.com/Workiva/over_react/pull/669
[#670]: https://github.com/Workiva/over_react/pull/670
[#671]: https://github.com/Workiva/over_react/pull/671
[#672]: https://github.com/Workiva/over_react/pull/672
[#673]: https://github.com/Workiva/over_react/pull/673
[#674]: https://github.com/Workiva/over_react/pull/674
[#675]: https://github.com/Workiva/over_react/pull/675
[#676]: https://github.com/Workiva/over_react/pull/676
[#677]: https://github.com/Workiva/over_react/pull/677
[#678]: https://github.com/Workiva/over_react/pull/678
[#679]: https://github.com/Workiva/over_react/pull/679
[#680]: https://github.com/Workiva/over_react/pull/680
[#681]: https://github.com/Workiva/over_react/pull/681
[#682]: https://github.com/Workiva/over_react/pull/682
[#683]: https://github.com/Workiva/over_react/pull/683
[#684]: https://github.com/Workiva/over_react/pull/684
[#685]: https://github.com/Workiva/over_react/pull/685
[#686]: https://github.com/Workiva/over_react/pull/686
[#687]: https://github.com/Workiva/over_react/pull/687
[#688]: https://github.com/Workiva/over_react/pull/688
[#689]: https://github.com/Workiva/over_react/pull/689
[#690]: https://github.com/Workiva/over_react/pull/690
[#691]: https://github.com/Workiva/over_react/pull/691
[#692]: https://github.com/Workiva/over_react/pull/692
[#693]: https://github.com/Workiva/over_react/pull/693
[#694]: https://github.com/Workiva/over_react/pull/694
[#695]: https://github.com/Workiva/over_react/pull/695
[#696]: https://github.com/Workiva/over_react/pull/696
[#697]: https://github.com/Workiva/over_react/pull/697
[#698]: https://github.com/Workiva/over_react/pull/698
[#699]: https://github.com/Workiva/over_react/pull/699
[#700]: https://github.com/Workiva/over_react/pull/700
[#701]: https://github.com/Workiva/over_react/pull/701
[#702]: https://github.com/Workiva/over_react/pull/702
[#703]: https://github.com/Workiva/over_react/pull/703
[#704]: https://github.com/Workiva/over_react/pull/704
[#705]: https://github.com/Workiva/over_react/pull/705
[#706]: https://github.com/Workiva/over_react/pull/706
[#707]: https://github.com/Workiva/over_react/pull/707
[#708]: https://github.com/Workiva/over_react/pull/708
[#709]: https://github.com/Workiva/over_react/pull/709
[#710]: https://github.com/Workiva/over_react/pull/710
[#711]: https://github.com/Workiva/over_react/pull/711
[#712]: https://github.com/Workiva/over_react/pull/712
[#713]: https://github.com/Workiva/over_react/pull/713
[#714]: https://github.com/Workiva/over_react/pull/714
[#715]: https://github.com/Workiva/over_react/pull/715
[#716]: https://github.com/Workiva/over_react/pull/716
[#717]: https://github.com/Workiva/over_react/pull/717
[#718]: https://github.com/Workiva/over_react/pull/718
[#719]: https://github.com/Workiva/over_react/pull/719
[#720]: https://github.com/Workiva/over_react/pull/720
[#721]: https://github.com/Workiva/over_react/pull/721
[#722]: https://github.com/Workiva/over_react/pull/722
[#723]: https://github.com/Workiva/over_react/pull/723
[#724]: https://github.com/Workiva/over_react/pull/724
[#725]: https://github.com/Workiva/over_react/pull/725
[#726]: https://github.com/Workiva/over_react/pull/726
[#727]: https://github.com/Workiva/over_react/pull/727
[#728]: https://github.com/Workiva/over_react/pull/728
[#729]: https://github.com/Workiva/over_react/pull/729
[#730]: https://github.com/Workiva/over_react/pull/730
[#731]: https://github.com/Workiva/over_react/pull/731
[#732]: https://github.com/Workiva/over_react/pull/732
[#733]: https://github.com/Workiva/over_react/pull/733
[#734]: https://github.com/Workiva/over_react/pull/734
[#735]: https://github.com/Workiva/over_react/pull/735
[#736]: https://github.com/Workiva/over_react/pull/736
[#737]: https://github.com/Workiva/over_react/pull/737
[#738]: https://github.com/Workiva/over_react/pull/738
[#739]: https://github.com/Workiva/over_react/pull/739
[#740]: https://github.com/Workiva/over_react/pull/740
[#741]: https://github.com/Workiva/over_react/pull/741
[#742]: https://github.com/Workiva/over_react/pull/742
[#743]: https://github.com/Workiva/over_react/pull/743
[#744]: https://github.com/Workiva/over_react/pull/744
[#745]: https://github.com/Workiva/over_react/pull/745
[#746]: https://github.com/Workiva/over_react/pull/746
[#747]: https://github.com/Workiva/over_react/pull/747
[#748]: https://github.com/Workiva/over_react/pull/748
[#749]: https://github.com/Workiva/over_react/pull/749
[#750]: https://github.com/Workiva/over_react/pull/750
[#751]: https://github.com/Workiva/over_react/pull/751
[#752]: https://github.com/Workiva/over_react/pull/752
[#753]: https://github.com/Workiva/over_react/pull/753
[#754]: https://github.com/Workiva/over_react/pull/754
[#755]: https://github.com/Workiva/over_react/pull/755
[#756]: https://github.com/Workiva/over_react/pull/756
[#757]: https://github.com/Workiva/over_react/pull/757
[#758]: https://github.com/Workiva/over_react/pull/758
[#759]: https://github.com/Workiva/over_react/pull/759
[#760]: https://github.com/Workiva/over_react/pull/760
[#761]: https://github.com/Workiva/over_react/pull/761
[#762]: https://github.com/Workiva/over_react/pull/762
[#763]: https://github.com/Workiva/over_react/pull/763
[#764]: https://github.com/Workiva/over_react/pull/764
[#765]: https://github.com/Workiva/over_react/pull/765
[#766]: https://github.com/Workiva/over_react/pull/766
[#767]: https://github.com/Workiva/over_react/pull/767
[#768]: https://github.com/Workiva/over_react/pull/768
[#769]: https://github.com/Workiva/over_react/pull/769
[#770]: https://github.com/Workiva/over_react/pull/770
[#771]: https://github.com/Workiva/over_react/pull/771
[#772]: https://github.com/Workiva/over_react/pull/772
[#773]: https://github.com/Workiva/over_react/pull/773
[#774]: https://github.com/Workiva/over_react/pull/774
[#775]: https://github.com/Workiva/over_react/pull/775
[#776]: https://github.com/Workiva/over_react/pull/776
[#777]: https://github.com/Workiva/over_react/pull/777
[#778]: https://github.com/Workiva/over_react/pull/778
[#779]: https://github.com/Workiva/over_react/pull/779
[#780]: https://github.com/Workiva/over_react/pull/780
[#781]: https://github.com/Workiva/over_react/pull/781
[#782]: https://github.com/Workiva/over_react/pull/782
[#783]: https://github.com/Workiva/over_react/pull/783
[#784]: https://github.com/Workiva/over_react/pull/784
[#785]: https://github.com/Workiva/over_react/pull/785
[#786]: https://github.com/Workiva/over_react/pull/786
[#787]: https://github.com/Workiva/over_react/pull/787
[#788]: https://github.com/Workiva/over_react/pull/788
[#789]: https://github.com/Workiva/over_react/pull/789
[#790]: https://github.com/Workiva/over_react/pull/790
[#791]: https://github.com/Workiva/over_react/pull/791
[#792]: https://github.com/Workiva/over_react/pull/792
[#793]: https://github.com/Workiva/over_react/pull/793
[#794]: https://github.com/Workiva/over_react/pull/794
[#795]: https://github.com/Workiva/over_react/pull/795
[#796]: https://github.com/Workiva/over_react/pull/796
[#797]: https://github.com/Workiva/over_react/pull/797
[#798]: https://github.com/Workiva/over_react/pull/798
[#799]: https://github.com/Workiva/over_react/pull/799
[#800]: https://github.com/Workiva/over_react/pull/800
[#801]: https://github.com/Workiva/over_react/pull/801
[#802]: https://github.com/Workiva/over_react/pull/802
[#803]: https://github.com/Workiva/over_react/pull/803
[#804]: https://github.com/Workiva/over_react/pull/804
[#805]: https://github.com/Workiva/over_react/pull/805
[#806]: https://github.com/Workiva/over_react/pull/806
[#807]: https://github.com/Workiva/over_react/pull/807
[#808]: https://github.com/Workiva/over_react/pull/808
[#809]: https://github.com/Workiva/over_react/pull/809
[#810]: https://github.com/Workiva/over_react/pull/810
[#811]: https://github.com/Workiva/over_react/pull/811
[#812]: https://github.com/Workiva/over_react/pull/812
[#813]: https://github.com/Workiva/over_react/pull/813
[#814]: https://github.com/Workiva/over_react/pull/814
[#815]: https://github.com/Workiva/over_react/pull/815
[#816]: https://github.com/Workiva/over_react/pull/816
[#817]: https://github.com/Workiva/over_react/pull/817
[#818]: https://github.com/Workiva/over_react/pull/818
[#819]: https://github.com/Workiva/over_react/pull/819
[#820]: https://github.com/Workiva/over_react/pull/820
[#821]: https://github.com/Workiva/over_react/pull/821
[#822]: https://github.com/Workiva/over_react/pull/822
[#823]: https://github.com/Workiva/over_react/pull/823
[#824]: https://github.com/Workiva/over_react/pull/824
[#825]: https://github.com/Workiva/over_react/pull/825
[#826]: https://github.com/Workiva/over_react/pull/826
[#827]: https://github.com/Workiva/over_react/pull/827
[#828]: https://github.com/Workiva/over_react/pull/828
[#829]: https://github.com/Workiva/over_react/pull/829
[#830]: https://github.com/Workiva/over_react/pull/830
[#831]: https://github.com/Workiva/over_react/pull/831
[#832]: https://github.com/Workiva/over_react/pull/832
[#833]: https://github.com/Workiva/over_react/pull/833
[#834]: https://github.com/Workiva/over_react/pull/834
[#835]: https://github.com/Workiva/over_react/pull/835
[#836]: https://github.com/Workiva/over_react/pull/836
[#837]: https://github.com/Workiva/over_react/pull/837
[#838]: https://github.com/Workiva/over_react/pull/838
[#839]: https://github.com/Workiva/over_react/pull/839
[#840]: https://github.com/Workiva/over_react/pull/840
[#841]: https://github.com/Workiva/over_react/pull/841
[#842]: https://github.com/Workiva/over_react/pull/842
[#843]: https://github.com/Workiva/over_react/pull/843
[#844]: https://github.com/Workiva/over_react/pull/844
[#845]: https://github.com/Workiva/over_react/pull/845
[#846]: https://github.com/Workiva/over_react/pull/846
[#847]: https://github.com/Workiva/over_react/pull/847
[#848]: https://github.com/Workiva/over_react/pull/848
[#849]: https://github.com/Workiva/over_react/pull/849
[#850]: https://github.com/Workiva/over_react/pull/850
[#851]: https://github.com/Workiva/over_react/pull/851
[#852]: https://github.com/Workiva/over_react/pull/852
[#853]: https://github.com/Workiva/over_react/pull/853
[#854]: https://github.com/Workiva/over_react/pull/854
[#855]: https://github.com/Workiva/over_react/pull/855
[#856]: https://github.com/Workiva/over_react/pull/856
[#857]: https://github.com/Workiva/over_react/pull/857
[#858]: https://github.com/Workiva/over_react/pull/858
[#859]: https://github.com/Workiva/over_react/pull/859
[#860]: https://github.com/Workiva/over_react/pull/860
[#861]: https://github.com/Workiva/over_react/pull/861
[#862]: https://github.com/Workiva/over_react/pull/862
[#863]: https://github.com/Workiva/over_react/pull/863
[#864]: https://github.com/Workiva/over_react/pull/864
[#865]: https://github.com/Workiva/over_react/pull/865
[#866]: https://github.com/Workiva/over_react/pull/866
[#867]: https://github.com/Workiva/over_react/pull/867
[#868]: https://github.com/Workiva/over_react/pull/868
[#869]: https://github.com/Workiva/over_react/pull/869
[#870]: https://github.com/Workiva/over_react/pull/870
[#871]: https://github.com/Workiva/over_react/pull/871
[#872]: https://github.com/Workiva/over_react/pull/872
[#873]: https://github.com/Workiva/over_react/pull/873
[#874]: https://github.com/Workiva/over_react/pull/874
[#875]: https://github.com/Workiva/over_react/pull/875
[#876]: https://github.com/Workiva/over_react/pull/876
[#877]: https://github.com/Workiva/over_react/pull/877
[#878]: https://github.com/Workiva/over_react/pull/878
[#879]: https://github.com/Workiva/over_react/pull/879
[#880]: https://github.com/Workiva/over_react/pull/880
[#881]: https://github.com/Workiva/over_react/pull/881
[#882]: https://github.com/Workiva/over_react/pull/882
[#883]: https://github.com/Workiva/over_react/pull/883
[#884]: https://github.com/Workiva/over_react/pull/884
[#885]: https://github.com/Workiva/over_react/pull/885
[#886]: https://github.com/Workiva/over_react/pull/886
[#887]: https://github.com/Workiva/over_react/pull/887
[#888]: https://github.com/Workiva/over_react/pull/888
[#889]: https://github.com/Workiva/over_react/pull/889
[#890]: https://github.com/Workiva/over_react/pull/890
[#891]: https://github.com/Workiva/over_react/pull/891
[#892]: https://github.com/Workiva/over_react/pull/892
[#893]: https://github.com/Workiva/over_react/pull/893
[#894]: https://github.com/Workiva/over_react/pull/894
[#895]: https://github.com/Workiva/over_react/pull/895
[#896]: https://github.com/Workiva/over_react/pull/896
[#897]: https://github.com/Workiva/over_react/pull/897
[#898]: https://github.com/Workiva/over_react/pull/898
[#899]: https://github.com/Workiva/over_react/pull/899
[#900]: https://github.com/Workiva/over_react/pull/900
[#901]: https://github.com/Workiva/over_react/pull/901
[#902]: https://github.com/Workiva/over_react/pull/902
[#903]: https://github.com/Workiva/over_react/pull/903
[#904]: https://github.com/Workiva/over_react/pull/904
[#905]: https://github.com/Workiva/over_react/pull/905
[#906]: https://github.com/Workiva/over_react/pull/906
[#907]: https://github.com/Workiva/over_react/pull/907
[#908]: https://github.com/Workiva/over_react/pull/908
[#909]: https://github.com/Workiva/over_react/pull/909
[#910]: https://github.com/Workiva/over_react/pull/910
[#911]: https://github.com/Workiva/over_react/pull/911
[#912]: https://github.com/Workiva/over_react/pull/912
[#913]: https://github.com/Workiva/over_react/pull/913
[#914]: https://github.com/Workiva/over_react/pull/914
[#915]: https://github.com/Workiva/over_react/pull/915
[#916]: https://github.com/Workiva/over_react/pull/916
[#917]: https://github.com/Workiva/over_react/pull/917
[#918]: https://github.com/Workiva/over_react/pull/918
[#919]: https://github.com/Workiva/over_react/pull/919
[#920]: https://github.com/Workiva/over_react/pull/920
[#921]: https://github.com/Workiva/over_react/pull/921
[#922]: https://github.com/Workiva/over_react/pull/922
[#923]: https://github.com/Workiva/over_react/pull/923
[#924]: https://github.com/Workiva/over_react/pull/924
[#925]: https://github.com/Workiva/over_react/pull/925
[#926]: https://github.com/Workiva/over_react/pull/926
[#927]: https://github.com/Workiva/over_react/pull/927
[#928]: https://github.com/Workiva/over_react/pull/928
[#929]: https://github.com/Workiva/over_react/pull/929
[#930]: https://github.com/Workiva/over_react/pull/930
[#931]: https://github.com/Workiva/over_react/pull/931
[#932]: https://github.com/Workiva/over_react/pull/932
[#933]: https://github.com/Workiva/over_react/pull/933
[#934]: https://github.com/Workiva/over_react/pull/934
[#935]: https://github.com/Workiva/over_react/pull/935
[#936]: https://github.com/Workiva/over_react/pull/936
[#937]: https://github.com/Workiva/over_react/pull/937
[#938]: https://github.com/Workiva/over_react/pull/938
[#939]: https://github.com/Workiva/over_react/pull/939
[#940]: https://github.com/Workiva/over_react/pull/940
[#941]: https://github.com/Workiva/over_react/pull/941
[#942]: https://github.com/Workiva/over_react/pull/942
[#943]: https://github.com/Workiva/over_react/pull/943
[#944]: https://github.com/Workiva/over_react/pull/944
[#945]: https://github.com/Workiva/over_react/pull/945
[#946]: https://github.com/Workiva/over_react/pull/946
[#947]: https://github.com/Workiva/over_react/pull/947
[#948]: https://github.com/Workiva/over_react/pull/948
[#949]: https://github.com/Workiva/over_react/pull/949
[#950]: https://github.com/Workiva/over_react/pull/950
[#951]: https://github.com/Workiva/over_react/pull/951
[#952]: https://github.com/Workiva/over_react/pull/952
[#953]: https://github.com/Workiva/over_react/pull/953
[#954]: https://github.com/Workiva/over_react/pull/954
[#955]: https://github.com/Workiva/over_react/pull/955
[#956]: https://github.com/Workiva/over_react/pull/956
[#957]: https://github.com/Workiva/over_react/pull/957
[#958]: https://github.com/Workiva/over_react/pull/958
[#959]: https://github.com/Workiva/over_react/pull/959
[#960]: https://github.com/Workiva/over_react/pull/960
[#961]: https://github.com/Workiva/over_react/pull/961
[#962]: https://github.com/Workiva/over_react/pull/962
[#963]: https://github.com/Workiva/over_react/pull/963
[#964]: https://github.com/Workiva/over_react/pull/964
[#965]: https://github.com/Workiva/over_react/pull/965
[#966]: https://github.com/Workiva/over_react/pull/966
[#967]: https://github.com/Workiva/over_react/pull/967
[#968]: https://github.com/Workiva/over_react/pull/968
[#969]: https://github.com/Workiva/over_react/pull/969
[#970]: https://github.com/Workiva/over_react/pull/970
[#971]: https://github.com/Workiva/over_react/pull/971
[#972]: https://github.com/Workiva/over_react/pull/972
[#973]: https://github.com/Workiva/over_react/pull/973
[#974]: https://github.com/Workiva/over_react/pull/974
[#975]: https://github.com/Workiva/over_react/pull/975
[#976]: https://github.com/Workiva/over_react/pull/976
[#977]: https://github.com/Workiva/over_react/pull/977
[#978]: https://github.com/Workiva/over_react/pull/978
[#979]: https://github.com/Workiva/over_react/pull/979
[#980]: https://github.com/Workiva/over_react/pull/980
[#981]: https://github.com/Workiva/over_react/pull/981
[#982]: https://github.com/Workiva/over_react/pull/982
[#983]: https://github.com/Workiva/over_react/pull/983
[#984]: https://github.com/Workiva/over_react/pull/984
[#985]: https://github.com/Workiva/over_react/pull/985
[#986]: https://github.com/Workiva/over_react/pull/986
[#987]: https://github.com/Workiva/over_react/pull/987
[#988]: https://github.com/Workiva/over_react/pull/988
[#989]: https://github.com/Workiva/over_react/pull/989
[#990]: https://github.com/Workiva/over_react/pull/990
[#991]: https://github.com/Workiva/over_react/pull/991
[#992]: https://github.com/Workiva/over_react/pull/992
[#993]: https://github.com/Workiva/over_react/pull/993
[#994]: https://github.com/Workiva/over_react/pull/994
[#995]: https://github.com/Workiva/over_react/pull/995
[#996]: https://github.com/Workiva/over_react/pull/996
[#997]: https://github.com/Workiva/over_react/pull/997
[#998]: https://github.com/Workiva/over_react/pull/998
[#999]: https://github.com/Workiva/over_react/pull/999
