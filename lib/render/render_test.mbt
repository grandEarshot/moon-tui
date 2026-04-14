///|
test "render draws titled boxes with padding" {
  let element = @types.box_(
    @types.BoxProps::new().with_title("Hi").with_width(8).with_padding(1),
    [@types.text("x")],
  )
  let content = @styles.render_styled_text("x", @types.Style::new())

  assert_eq(
    "┌ Hi ┐\n│ \{content}  │\n└────┘",
    render_with_width(element, 8),
  )
}

///|
test "render combines styled streaming text and row gaps" {
  let style = @types.Style::new().bold().fg(@types.Color::Blue)
  let streamed = render(@types.streaming("go", style))
  let expected = @terminal.bold() +
    @styles.color_to_fg(@types.Color::Blue) +
    "go▌" +
    @terminal.reset()
  assert_eq(expected, streamed)

  let row = @types.row_(@types.RowProps::new().with_gap(2), [
    @types.text("A"),
    @types.text("B"),
  ])
  let expected_row = @styles.render_styled_text("A", @types.Style::new()) +
    "  " +
    @styles.render_styled_text("B", @types.Style::new())
  assert_eq(expected_row, render_with_width(row, 20))
}

///|
test "render shows confirm modal title body and actions" {
  let modal = @types.modal(@types.modal_confirm("Delete", 20), [
    @types.text("Really?"),
  ])
  let output = render_with_width(modal, 40)

  assert_true(output.contains("CONFIRM Delete"))
  assert_true(output.contains("Really?"))
  assert_true(output.contains("[Enter] 确认  [Esc] 取消"))
}
