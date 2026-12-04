// @dart=2.19
import 'package:over_react/over_react.dart';

part 'with_comment.over_react.g.dart';

UiFactory<WithCommentProps> WithComment = castUiFactory(_$WithComment); // ignore: undefined_identifier

mixin WithCommentProps on UiProps {
  String? foo;
}

class WithCommentComponent extends UiComponent2<WithCommentProps> {
  @override
  render() => Dom.div()(props.foo);
}
