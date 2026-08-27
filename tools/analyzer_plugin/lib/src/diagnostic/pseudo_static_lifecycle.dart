import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:over_react_analyzer_plugin/src/diagnostic/visitors/non_static_reference_visitor.dart';

const staticMethodNames = ['getDefaultProps', 'defaultProps', 'getDerivedStateFromProps', 'propTypes'];
const allowedInstanceMembers = [
  'newProps',
  'newState',
  'typedPropsFactory',
  'typedPropsFactoryJs',
  'typedStateFactory',
  'typedStateFactoryJs',
  'keyForProp',
];

class PseudoStaticLifecycleRule extends AnalysisRule {
  PseudoStaticLifecycleRule()
      : super(
          name: 'over_react_pseudo_static_lifecycle',
          description: r'Never reference instance members within ReactJS "static" lifecycle methods.',
        );

  static const code = LintCode(
    'over_react_pseudo_static_lifecycle',
    "Unsupported instance member used inside of '{0}', which should be treated as if it were 'static'."
        " Only super-calls and the following utility methods are allowed:"
        " 'newProps', 'newState', 'typedPropsFactory', 'typedStateFactory', 'keyForProp'.",
    severity: DiagnosticSeverity.ERROR,
    correctionMessage: "Try using only information provided in arguments"
        " and converting any custom prop/state helper methods in use to be 'static'.",
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    final visitor = _PseudoStaticLifecycleVisitor(this);
    registry.addClassDeclaration(this, visitor);
    registry.addMixinDeclaration(this, visitor);
  }
}

class _PseudoStaticLifecycleVisitor extends SimpleAstVisitor<void> {
  _PseudoStaticLifecycleVisitor(this.rule);

  final PseudoStaticLifecycleRule rule;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    _checkMembers(node.body.members);
  }

  @override
  void visitMixinDeclaration(MixinDeclaration node) {
    _checkMembers(node.body.members);
  }

  void _checkMembers(List<ClassMember> members) {
    final lifecycleVisitor = LifecycleMethodVisitor();
    for (final member in members) {
      if (member is MethodDeclaration && staticMethodNames.contains(member.name.lexeme)) {
        final visitor = ReferenceVisitor();
        member.body.accept(visitor);
        lifecycleVisitor.nonStaticReferences.addAll(visitor.nonStaticReferences);
      }
    }

    for (final reference in lifecycleVisitor.nonStaticReferences) {
      if (reference is SimpleIdentifier && allowedInstanceMembers.contains(reference.name)) {
        continue;
      }

      int? offset;
      int? end;

      final enclosingMethodName = reference.thisOrAncestorOfType<MethodDeclaration>()!.name;
      if (reference is SuperExpression || reference is ThisExpression) {
        final parent = reference.parent;
        if (parent is MethodInvocation) {
          if (parent.methodName.name == enclosingMethodName.lexeme) {
            continue;
          } else {
            offset = parent.offset;
            end = parent.methodName.end;
          }
        } else if (parent is PropertyAccess) {
          if (parent.propertyName.name == enclosingMethodName.lexeme) {
            continue;
          } else {
            offset = parent.offset;
            end = parent.end;
          }
        }
      }

      offset ??= reference.offset;
      end ??= reference.end;

      rule.reportAtOffset(
        offset,
        end - offset,
        arguments: [enclosingMethodName.lexeme],
      );
    }
  }
}

class LifecycleMethodVisitor extends GeneralizingAstVisitor<void> {
  List<Expression> nonStaticReferences = [];
}
