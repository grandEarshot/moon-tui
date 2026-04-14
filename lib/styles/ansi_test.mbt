///|
test "display_width ignores ANSI and counts wide characters" {
  let styled = @terminal.bold() + "ab中┌" + @terminal.reset()
  assert_eq(5, display_width(styled))
}

///|
test "wrap_text wraps words and preserves explicit lines" {
  assert_eq("one\ntwo", wrap_text("one two", 3))
  assert_eq("ab\ncd\nef", wrap_text("ab cd\nef", 2))
}
