import 'package:analyzer/dart/element/element.dart';

extension EnclosingElementUtils on Element {
  /// The same as [Element.enclosingElement], but also returns the enclosing element for elements where
  /// the analyzer unexpectedly returns `null`.
  ///
  /// As of analyzer 14.7.0, [LocalFunctionElement.enclosingElement] returns `null` for local function declarations
  /// (e.g., `void foo() {}` inside another function), even though its fragment's enclosing fragment is available.
  Element? get enclosingElementOrFromFragment => enclosingElement ?? firstFragment.enclosingFragment?.element;
}
