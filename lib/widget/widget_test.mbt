///|
test "render_progress_bar supports percent labels and styles" {
  let plain = render_progress_bar(
    @types.ProgressBarProps::new()
    .with_width(4)
    .with_chars("#", "-")
    .with_progress(0.5),
  )
  assert_eq("##-- 50%", plain)

  let colored = render_progress_bar(
    @types.ProgressBarProps::new()
    .with_width(4)
    .with_chars("#", "-")
    .with_progress(0.5)
    .with_color(@types.Color::Green),
  )
  let expected = @styles.render_styled_text(
    "##-- 50%",
    @types.Style::new().fg(@types.Color::Green),
  )
  assert_eq(expected, colored)
}

///|
test "render_table highlights selected rows and shows the visible range" {
  let props = @types.TableProps::new()
    .with_columns([3, 2])
    .with_headers(["Key", "V"])
    .with_selected(1)
    .with_scroll(1)
    .with_max_rows(2)
  let rows = [
    @types.table_row(["one", "1"]),
    @types.table_row(["two", "2"]),
    @types.table_row(["tri", "3"]),
  ]
  let output = render_table(props, rows)

  assert_true(output.contains("[Showing 2-3 of 3]"))
  assert_true(output.contains("Key"))
  assert_true(
    output.contains(
      @styles.render_styled_text("> two 2  ", @types.Style::new().reverse()),
    ),
  )
}

///|
test "render_select supports collapsed and expanded views" {
  assert_eq("Select... ▼", render_select(@types.SelectProps::new()))

  let expanded = render_select(
    @types.SelectProps::new()
    .with_options(["one", "two", "three"])
    .with_selected(1)
    .with_expanded(true)
    .with_max_height(2),
  )
  let highlight = @styles.render_styled_text(
    "two",
    @types.Style::new().reverse(),
  )
  assert_eq(
    "  one\n> \{highlight}\n  ... and 1 more\n  [Esc to close]",
    expanded,
  )
}

///|
test "render_scrollable applies offsets and scrollbar markers" {
  let props = @types.ScrollableProps::new()
    .with_height(3)
    .with_offset(1)
    .with_scrollbar(true)
  let output = render_scrollable(
    props,
    [
      @types.text("one"),
      @types.text("two"),
      @types.text("three"),
      @types.text("four"),
    ],
    child => {
      match child {
        @types.Element::Text(text, _) => text
        _ => ""
      }
    },
  )

  assert_eq("two ▲\nthree █\nfour ▼", output)
}
