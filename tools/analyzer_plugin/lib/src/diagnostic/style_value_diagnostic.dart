import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:over_react_analyzer_plugin/src/component_usage.dart';
import 'package:over_react_analyzer_plugin/src/rules/component_usage_rule.dart';
import 'package:over_react_analyzer_plugin/src/util/ast_util.dart';

class StyleValueRule extends MultiComponentUsageRule {
  StyleValueRule()
      : super(
          name: 'over_react_style_value',
          description: r'Do not use string CSS property values without specifying a unit.',
        );

  static const code = LintCode(
    'over_react_style_missing_unit',
    'CSS property value is missing a unit, and will be ignored by React.',
    severity: DiagnosticSeverity.ERROR,
    correctionMessage: "Try adding a unit, or using a 'num' instead of 'String' (in which case 'px' will be inferred).",
  );

  static const propertyCode = LintCode(
    'over_react_style_camel_case',
    'CSS properties must be camelCase, not kebab-case.',
    severity: DiagnosticSeverity.ERROR,
  );

  @override
  List<LintCode> get diagnosticCodes => [code, propertyCode];

  @override
  void checkComponentUsage(RuleContext context, FluentComponentUsage usage, InvocationExpression node) {
    final styleEntries = <MapLiteralEntry>[];
    for (final prop in usage.cascadedProps) {
      if (prop.name.name == 'style') {
        prop.rightHandSide.accept(_RecursiveMapLiteralEntryVisitor(styleEntries.add));
      }
    }

    for (final entry in styleEntries) {
      final propertyName = getConstOrLiteralStringValueFrom(entry.key);
      if (propertyName == null || _isCustomProperty(propertyName)) continue;

      if (propertyName.contains('-')) {
        reportAtNode(entry.key, diagnosticCode: propertyCode);
      }

      if (unitlessNumberStyles.contains(propertyName)) {
        continue;
      }

      final stringValue = getConstOrLiteralStringValueFrom(entry.value);
      if (stringValue == null) continue;

      if (num.tryParse(stringValue) != null) {
        reportAtNode(entry.value, diagnosticCode: code);
      }
    }
  }
}

String _spinalToCamelCase(String spinal) {
  final parts = spinal.split('-').toList();
  return parts[0] + parts.skip(1).map(capitalize).join('');
}

String capitalize(String string) {
  if (string.isEmpty) return string;
  return string[0].toUpperCase() + string.substring(1);
}

class _RecursiveMapLiteralEntryVisitor extends RecursiveAstVisitor<void> {
  _RecursiveMapLiteralEntryVisitor(this.onMapLiteralEntry);

  final void Function(MapLiteralEntry) onMapLiteralEntry;

  @override
  void visitMapLiteralEntry(MapLiteralEntry node) {
    onMapLiteralEntry(node);
    node.visitChildren(this);
  }
}

bool _isCustomProperty(String propertyName) => propertyName.startsWith('--');

const unitlessNumberStyles = {
  'animationIterationCount',
  'borderImageOutset',
  'borderImageSlice',
  'borderImageWidth',
  'boxFlex',
  'boxFlexGroup',
  'boxOrdinalGroup',
  'columnCount',
  'flex',
  'flexGrow',
  'flexPositive',
  'flexShrink',
  'flexNegative',
  'flexOrder',
  'gridRow',
  'gridRowEnd',
  'gridRowSpan',
  'gridRowStart',
  'gridColumn',
  'gridColumnEnd',
  'gridColumnSpan',
  'gridColumnStart',
  'fontWeight',
  'lineClamp',
  'lineHeight',
  'opacity',
  'order',
  'orphans',
  'tabSize',
  'widows',
  'zIndex',
  'zoom',
  'fillOpacity',
  'floodOpacity',
  'stopOpacity',
  'strokeDasharray',
  'strokeDashoffset',
  'strokeMiterlimit',
  'strokeOpacity',
  'strokeWidth'
};

String _stringLiteral(String? content, {bool quote = true, bool useSingleQuote = true}) {
  if (content == null) {
    return 'null';
  }

  const BACKSPACE = 0x08;
  const TAB = 0x09;
  const NEWLINE = 0x0a;
  const CARRIAGE_RETURN = 0x0d;
  const FORM_FEED = 0x0c;
  const DOLLAR_SIGN = 0x24;
  const SINGLE_QUOTE = 0x27;
  const DOUBLE_QUOTE = 0x22;
  const CHAR_0 = 0x30;
  const BACKSLASH = 0x5c;
  const CHAR_b = 0x62;
  const CHAR_f = 0x66;
  const CHAR_n = 0x6e;
  const CHAR_r = 0x72;
  const CHAR_t = 0x74;
  const CHAR_u = 0x75;

  var quoteChar = useSingleQuote ? SINGLE_QUOTE : DOUBLE_QUOTE;

  var buffer = StringBuffer();

  void writeStringSlice(String string, int start, int end) {
    buffer.write(string.substring(start, end));
  }

  void writeCharCode(int charCode) {
    buffer.writeCharCode(charCode);
  }

  void writeString(String string) {
    buffer.write(string);
  }

  int hexDigit(int x) => x < 10 ? 48 + x : 87 + x;

  if (quote) {
    writeCharCode(quoteChar);
  }

  var offset = 0;
  final length = content.length;
  for (var i = 0; i < length; i++) {
    var charCode = content.codeUnitAt(i);
    if (charCode > BACKSLASH) continue;
    if (charCode < 32) {
      if (i > offset) writeStringSlice(content, offset, i);
      offset = i + 1;
      writeCharCode(BACKSLASH);
      switch (charCode) {
        case BACKSPACE:
          writeCharCode(CHAR_b);
          break;
        case TAB:
          writeCharCode(CHAR_t);
          break;
        case NEWLINE:
          writeCharCode(CHAR_n);
          break;
        case FORM_FEED:
          writeCharCode(CHAR_f);
          break;
        case CARRIAGE_RETURN:
          writeCharCode(CHAR_r);
          break;
        default:
          writeCharCode(CHAR_u);
          writeCharCode(CHAR_0);
          writeCharCode(CHAR_0);
          writeCharCode(hexDigit((charCode >> 4) & 0xf));
          writeCharCode(hexDigit(charCode & 0xf));
          break;
      }
    } else if (charCode == quoteChar || charCode == BACKSLASH || charCode == DOLLAR_SIGN) {
      if (i > offset) writeStringSlice(content, offset, i);
      offset = i + 1;
      writeCharCode(BACKSLASH);
      writeCharCode(charCode);
    }
  }

  if (offset == 0) {
    writeString(content);
  } else if (offset < length) {
    writeStringSlice(content, offset, length);
  }

  if (quote) {
    writeCharCode(quoteChar);
  }

  return buffer.toString();
}
