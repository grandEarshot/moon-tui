// textarea.mbt - 测试多行文本输入

///|
/// 应用状态
struct Model {
  textarea : @types.TextAreaProps
  mode : Mode
}

///|
enum Mode {
  Edit
  View
}

///|
/// 初始化
fn init_model() -> (Model, @core.Cmd) {
  let ta = @types.TextAreaProps::new()
    .with_content("这是第一行\n这是第二行\n这是第三行")
    .with_focused(true)
    .with_max_rows(8)

  ({ textarea: ta, mode: Mode::Edit }, @core.none())
}

///|
/// 更新
fn update(model : Model, msg : @core.Msg) -> (Model, @core.Cmd) {
  match msg {
    @core.Msg::KeyPress(k) =>
      match model.mode {
        Mode::Edit => handle_edit(model, k)
        Mode::View => handle_view(model, k)
      }
    @core.Msg::Resize(_, _) => (model, @core.none())
    @core.Msg::Tick(_) => (model, @core.none())
  }
}

///|
/// 处理编辑模式
fn handle_edit(model : Model, key : @types.Key) -> (Model, @core.Cmd) {
  match key {
    @types.Key::Ctrl(@types.Key::Char('c')) => (model, @core.quit())
    @types.Key::Char(c) => {
      let new_ta = model.textarea.insert_char(c)
      ({ textarea: new_ta, mode: model.mode }, @core.none())
    }
    @types.Key::Utf8(s) => {
      // 处理 UTF-8 字符
      let mut new_ta = model.textarea
      for c in s.iter() {
        new_ta = new_ta.insert_char(c)
      }
      ({ textarea: new_ta, mode: model.mode }, @core.none())
    }
    @types.Key::Enter => {
      let new_ta = model.textarea.insert_char('\n')
      ({ textarea: new_ta, mode: model.mode }, @core.none())
    }
    @types.Key::Backspace => {
      let new_ta = model.textarea.backspace()
      ({ textarea: new_ta, mode: model.mode }, @core.none())
    }
    @types.Key::Up => {
      let new_ta = model.textarea.move_cursor(@types.TextAreaDirection::Up)
      ({ textarea: new_ta, mode: model.mode }, @core.none())
    }
    @types.Key::Down => {
      let new_ta = model.textarea.move_cursor(@types.TextAreaDirection::Down)
      ({ textarea: new_ta, mode: model.mode }, @core.none())
    }
    @types.Key::Left => {
      let new_ta = model.textarea.move_cursor(@types.TextAreaDirection::Left)
      ({ textarea: new_ta, mode: model.mode }, @core.none())
    }
    @types.Key::Right => {
      let new_ta = model.textarea.move_cursor(@types.TextAreaDirection::Right)
      ({ textarea: new_ta, mode: model.mode }, @core.none())
    }
    @types.Key::Escape => {
      let new_ta = model.textarea.with_focused(false)
      ({ textarea: new_ta, mode: Mode::View }, @core.none())
    }
    _ => (model, @core.none())
  }
}

///|
/// 处理查看模式
fn handle_view(model : Model, key : @types.Key) -> (Model, @core.Cmd) {
  match key {
    @types.Key::Ctrl(@types.Key::Char('c')) => (model, @core.quit())
    @types.Key::Char('i') => {
      let new_ta = model.textarea.with_focused(true)
      ({ textarea: new_ta, mode: Mode::Edit }, @core.none())
    }
    @types.Key::Char('q') | @types.Key::Escape => (model, @core.quit())
    _ => (model, @core.none())
  }
}

///|
/// 视图
fn view(model : Model) -> @types.Element {
  let title_style = @types.Style::new().bold().fg(@types.Color::Cyan)
  let help_style = @types.Style::new().fg(@types.Color::BrightBlack)
  let info_style = @types.Style::new().fg(@types.Color::Green)

  let children : Array[@types.Element] = []

  children.push(@types.styled("=== 多行文本编辑器 ===", title_style))
  children.push(@types.spacer(0, 1))

  // 显示当前模式和光标位置
  let mode_text = match model.mode {
    Mode::Edit => "编辑模式"
    Mode::View => "查看模式"
  }
  children.push(
    @types.styled(
      "模式: \{mode_text} | 光标: (\{model.textarea.cursor_row}, \{model.textarea.cursor_col})",
      info_style,
    ),
  )
  children.push(@types.spacer(0, 1))

  // 文本区域
  let ta_box = @types.BoxProps::new().with_title("Content").with_width(60)
  let ta_children : Array[@types.Element] = []
  ta_children.push(@types.textarea(model.textarea))
  children.push(@types.box_(ta_box, ta_children))

  children.push(@types.spacer(0, 1))

  // 行数和字符数统计
  let line_count = model.textarea.lines.length()
  let char_count = model.textarea.get_content().length()
  children.push(
    @types.styled(
      "行数: \{line_count} | 字符数: \{char_count}",
      info_style,
    ),
  )
  children.push(@types.spacer(0, 1))

  // 帮助信息
  match model.mode {
    Mode::Edit =>
      children.push(
        @types.styled(
          "方向键移动 | Enter换行 | Backspace删除 | Esc退出编辑", help_style,
        ),
      )
    Mode::View =>
      children.push(@types.styled("i: 编辑 | q: 退出", help_style))
  }

  let box_props = @types.BoxProps::new()
    .with_title("TextArea Demo")
    .with_width(70)

  @types.box_(box_props, children)
}

///|
fn main {
  @core.run(init_model, update, view)
}
