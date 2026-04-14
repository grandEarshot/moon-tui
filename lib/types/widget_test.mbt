///|
test "TextAreaProps edits content across lines" {
  let initial = TextAreaProps::new().with_content("ab").with_cursor(0, 1)
  let inserted = initial.insert_char('X')
  assert_eq("aXb", inserted.get_content())
  assert_eq(2, inserted.cursor_col)

  let split = inserted.insert_char('\n')
  assert_eq("aX\nb", split.get_content())
  assert_eq(1, split.cursor_row)
  assert_eq(0, split.cursor_col)

  let merged = split.backspace()
  assert_eq("aXb", merged.get_content())
  assert_eq(0, merged.cursor_row)
  assert_eq(2, merged.cursor_col)
}

///|
test "TextAreaProps keeps the cursor visible" {
  let textarea = TextAreaProps::new()
    .with_content("1\n2\n3\n4")
    .with_max_rows(2)
    .with_cursor(3, 0)

  let visible = textarea.ensure_cursor_visible()
  assert_eq(2, visible.scroll_offset)
}

///|
test "InputProps edits text and navigates history" {
  let input = InputProps::new().insert_text("hello")
  let edited = input.move_cursor_left().move_cursor_left().insert_text("X")

  assert_eq("helXlo", edited.value)
  assert_eq(4, edited.cursor_pos)

  let deleted = edited.delete()
  assert_eq("helXo", deleted.value)

  let backspaced = deleted.backspace()
  assert_eq("helo", backspaced.value)

  let committed = backspaced.commit()
  assert_eq("", committed.value)
  assert_eq(0, committed.cursor_pos)
  assert_eq(1, committed.history.length())
  assert_eq("helo", committed.history[0])

  let recalled = committed.history_prev()
  assert_eq("helo", recalled.value)
  assert_eq(4, recalled.cursor_pos)

  let restored = recalled.history_next()
  assert_eq("", restored.value)
  assert_true(restored.history_index is None)
}

///|
test "InputProps clamps max length and restores draft after history browse" {
  let input = InputProps::new().with_max_length(4).insert_text("abcdef")
  assert_eq("abcd", input.value)
  assert_eq(4, input.cursor_pos)

  let browsing = input
    .with_value("xy")
    .with_history(["first", "second"])
    .history_prev()
  assert_eq("second", browsing.value)
  assert_eq(6, browsing.cursor_pos)

  let restored = browsing.history_next()
  assert_eq("xy", restored.value)
  assert_true(restored.history_index is None)
}

///|
test "ScrollableProps follows tail until manual scrolling" {
  let scroll = ScrollableProps::new().with_height(3).with_auto_scroll(true)

  assert_eq(7, scroll.resolve_offset(10))

  let manual = scroll.page_up()
  assert_eq(false, manual.follow_tail)
  assert_eq(0, manual.resolve_offset(10))

  let resumed = manual.resume_follow_tail()
  assert_eq(true, resumed.follow_tail)
  assert_eq(7, resumed.resolve_offset(10))
}

///|
test "TextAreaProps clamps cursor movement at content boundaries" {
  let textarea = TextAreaProps::new().with_content("a\nbc").with_cursor(99, 99)
  assert_eq(1, textarea.cursor_row)
  assert_eq(2, textarea.cursor_col)

  let left = textarea.move_cursor(TextAreaDirection::Left)
  assert_eq(1, left.cursor_row)
  assert_eq(1, left.cursor_col)

  let home = left
    .move_cursor(TextAreaDirection::Left)
    .move_cursor(TextAreaDirection::Left)
  assert_eq(0, home.cursor_row)
  assert_eq(1, home.cursor_col)

  let down = home.move_cursor(TextAreaDirection::Down)
  assert_eq(1, down.cursor_row)
  assert_eq(1, down.cursor_col)
}

///|
test "modal helpers and spinner helpers construct supported variants" {
  let warning = modal_warning("Careful", 40)
  assert_eq("Careful", warning.title)
  assert_eq(40, warning.width)
  assert_true(warning.modal_type is ModalType::Warning)

  let info = modal_info("Heads up", 24).with_close(false)
  let error = modal_error("Boom", 28)
  let confirm = modal_confirm("Ship it?", 32)
  assert_true(info.modal_type is ModalType::Info)
  assert_eq(false, info.show_close)
  assert_true(error.modal_type is ModalType::Error)
  assert_true(confirm.modal_type is ModalType::Confirm)

  let line = SpinnerProps::line()
  let dots = SpinnerProps::dots()
  let circle = SpinnerProps::circle()
  let moon = SpinnerProps::moon()
  let simple = SpinnerProps::simple()
  let advanced = SpinnerProps::line()
    .with_frame(1)
    .with_text("loading")
    .with_style(Style::new().fg(Color::Blue))

  assert_true(line.spinner_type is SpinnerType::Line)
  assert_true(dots.spinner_type is SpinnerType::Dots)
  assert_true(circle.spinner_type is SpinnerType::Circle)
  assert_true(moon.spinner_type is SpinnerType::Moon)
  assert_true(simple.spinner_type is SpinnerType::Simple)

  assert_eq("|", line.get_frame_char())
  assert_eq("⠋", dots.get_frame_char())
  assert_eq("◜", circle.get_frame_char())
  assert_eq("🌑", moon.get_frame_char())
  assert_eq("-", simple.get_frame_char())
  assert_eq("/", advanced.get_frame_char())
  assert_eq("loading", advanced.text)
  assert_true(advanced.style.fg is Some(Color::Blue))
}
