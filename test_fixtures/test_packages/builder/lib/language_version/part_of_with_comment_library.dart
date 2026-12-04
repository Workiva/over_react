// @dart=2.19
part of with_comment_library;

UiFactory<WithCommentPartOfLibProps> WithCommentPartOfLib = castUiFactory(_$WithCommentPartOfLib); // ignore: undefined_identifier

mixin WithCommentPartOfLibProps on UiProps {
  String? foo;
}

class WithCommentPartOfLibComponent extends UiComponent2<WithCommentPartOfLibProps> {
  @override
  render() => Dom.div()(props.foo);
}
