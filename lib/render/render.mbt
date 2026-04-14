// render.mbt - Element 树渲染为 ANSI 字符串

// 从 types 模块导入类型

///|
type Element = @types.Element

///|
type Style = @types.Style

///|
type BoxProps = @types.BoxProps

///|
type ListProps = @types.ListProps

///|
type InputProps = @types.InputProps

///|
type TextAreaProps = @types.TextAreaProps

///|
type RowProps = @types.RowProps

///|
type ColumnProps = @types.ColumnProps

///|
type Align = @types.Align

///|
type ModalProps = @types.ModalProps

///|
type ModalType = @types.ModalType

///|
type SpinnerProps = @types.SpinnerProps

///|
/// 渲染元素为字符串
pub fn render(element : Element) -> String {
  render_with_width(element, 80) // 默认 80 列
}

///|
/// 渲染元素（指定最大宽度）
pub fn render_with_width(element : Element, max_width : Int) -> String {
  match element {
    Element::Text(s, style) => @styles.render_styled_text(s, style)
    Element::WrappedText(s, style, wrap_width) =>
      render_wrapped_text(s, style, wrap_width)
    Element::StreamText(s, style, streaming) =>
      render_stream_text(s, style, streaming)
    Element::Box(props, children) => render_box(props, children, max_width)
    Element::List(props, items) => render_list(props, items)
    Element::Input(props) => render_input(props)
    Element::TextArea(props) => render_textarea(props, max_width)
    Element::Row(props, children) => render_row(props, children, max_width)
    Element::Column(props, children) =>
      render_column(props, children, max_width)
    Element::Spacer(w, h) => render_spacer(w, h)
    Element::ProgressBar(props) => @widget.render_progress_bar(props)
    Element::Table(props, rows) => @widget.render_table(props, rows)
    Element::Select(props) => @widget.render_select(props)
    Element::Scrollable(props, children) =>
      @widget.render_scrollable(props, children, child => {
        render_with_width(child, max_width)
      })
    Element::Modal(props, children) => render_modal(props, children, max_width)
    Element::Spinner(props) => render_spinner(props)
  }
}

///|
/// 渲染自动换行文本
fn render_wrapped_text(s : String, style : Style, max_width : Int) -> String {
  let wrapped = @styles.wrap_text(s, max_width)
  @styles.render_styled_text(wrapped, style)
}

///|
/// 渲染流式文本（带闪烁光标表示正在输出）
fn render_stream_text(s : String, style : Style, streaming : Bool) -> String {
  let parts : Array[String] = []

  // 开启样式
  if style.bold {
    parts.push(@terminal.bold())
  }
  if style.underline {
    parts.push(@terminal.underline())
  }
  if style.italic {
    parts.push(@terminal.italic())
  }
  if style.reverse {
    parts.push(@terminal.reverse())
  }
  if style.dim {
    parts.push(@terminal.dim())
  }

  // 颜色
  match style.fg {
    Some(c) => parts.push(@styles.color_to_fg(c))
    None => ignore(())
  }
  match style.bg {
    Some(c) => parts.push(@styles.color_to_bg(c))
    None => ignore(())
  }

  // 文本内容
  parts.push(s)

  // 如果正在流式输出，添加光标指示
  if streaming {
    parts.push("▌") // 使用块字符作为流式光标
  }

  // 重置样式
  parts.push(@terminal.reset())

  parts.iter().join("")
}

///|
/// 渲染 Box
fn render_box(
  props : BoxProps,
  children : Array[Element],
  max_width : Int,
) -> String {
  let width = match props.width {
    Some(w) => w
    None => max_width
  }

  let inner_width = if props.border { width - 2 } else { width }
  let inner_width = inner_width - props.padding * 2

  // 渲染子元素
  let content_lines : Array[String] = []
  for child in children {
    let child_render = render_with_width(child, inner_width)
    let lines = child_render.split("\n").to_array()
    for line in lines {
      content_lines.push(line.to_string())
    }
  }

  let mut result = ""

  // 顶部边框
  if props.border {
    let title_part = match props.title {
      Some(t) => " \{t} "
      None => ""
    }
    let border_h = @terminal.border_h()
    let title_len = @styles.display_width(title_part)
    let h_count = inner_width - title_len
    if h_count < 0 {
      result = result +
        "\{@terminal.border_tl()}\{border_h.repeat(inner_width)}\{@terminal.border_tr()}\n"
    } else {
      result = result +
        "\{@terminal.border_tl()}\{border_h.repeat(h_count / 2)}\{title_part}\{border_h.repeat(h_count - h_count / 2)}\{@terminal.border_tr()}\n"
    }
  }

  // 内容行
  for line in content_lines {
    // 添加 padding
    let padded = " ".repeat(props.padding) + line + " ".repeat(props.padding)
    let aligned = align_text(padded, inner_width, props.align)

    if props.border {
      result = result +
        "\{@terminal.border_v()}\{aligned}\{@terminal.border_v()}\n"
    } else {
      result = result + "\{aligned}\n"
    }
  }

  // 底部边框
  if props.border {
    let border_h = @terminal.border_h()
    result = result +
      "\{@terminal.border_bl()}\{border_h.repeat(inner_width)}\{@terminal.border_br()}"
  }

  result
}

///|
/// 渲染列表
fn render_list(props : ListProps, items : Array[Element]) -> String {
  let mut result = ""
  let mut i = 0
  let len = items.length()
  while i < len {
    let item = items[i]
    let prefix = match props.selected {
      Some(idx) if idx == i => "> "
      _ => "  "
    }
    if i > 0 {
      result = result + "\n"
    }
    result = result + prefix + render(item)
    i = i + 1
  }
  result
}

///|
/// 渲染输入框
fn render_input(props : InputProps) -> String {
  if props.value.length() == 0 {
    if props.focused {
      return "│" + props.placeholder
    }
    return props.placeholder
  }

  if !props.focused {
    return props.value
  }

  let cursor_pos = if props.cursor_pos < 0 {
    0
  } else if props.cursor_pos > props.value.length() {
    props.value.length()
  } else {
    props.cursor_pos
  }
  let before = props.value[:cursor_pos].to_string()
  let after = props.value[cursor_pos:].to_string()
  before + "│" + after
}

///|
/// 渲染多行文本输入
fn render_textarea(props : TextAreaProps, _max_width : Int) -> String {
  let visible_rows = match props.max_rows {
    Some(r) => r
    None => props.lines.length()
  }

  let total_lines = props.lines.length()

  // 计算可见范围
  let start_row = props.scroll_offset
  let end_row = if props.scroll_offset + visible_rows > total_lines {
    total_lines
  } else {
    props.scroll_offset + visible_rows
  }

  // 是否需要滚动条
  let need_scrollbar = total_lines > visible_rows

  let mut result = ""
  let mut i = 0

  while i < visible_rows {
    let line_idx = start_row + i

    // 渲染内容
    if line_idx < total_lines {
      let line = props.lines[line_idx]

      // 如果是光标所在行且聚焦，显示光标
      if props.focused && line_idx == props.cursor_row {
        let before = line[:props.cursor_col].to_string()
        let after = line[props.cursor_col:].to_string()
        result = result + before + "│" + after
      } else {
        result = result + line
      }
    } else {
      // 空行占位
      result = result + " "
    }

    // 滚动条（独立列）
    if need_scrollbar {
      let scrollbar_char = if i == 0 {
        // 顶部箭头
        if start_row == 0 {
          "·"
        } else {
          "↑"
        }
      } else if i == visible_rows - 1 {
        // 底部箭头
        if end_row >= total_lines {
          "·"
        } else {
          "↓"
        }
        // 中间：计算当前位置
      } else if total_lines <= visible_rows {
        " "
      } else {
        // 计算滑块位置
        let scroll_percent = start_row.to_double() /
          (total_lines - visible_rows).to_double().max(1.0)
        let thumb_position = (scroll_percent * (visible_rows - 3).to_double() +
        1.0).to_int()
        if i == thumb_position {
          "■" // 滑块
        } else {
          "│" // 轨道
        }
      }
      result = result + " " + scrollbar_char
    }

    if i < visible_rows - 1 {
      result = result + "\n"
    }
    i = i + 1
  }

  result
}

///|
/// 渲染水平布局
fn render_row(
  props : RowProps,
  children : Array[Element],
  max_width : Int,
) -> String {
  if children.length() == 0 {
    return ""
  }

  // 渲染所有子元素
  let rendered : Array[Array[String]] = []
  let mut total_width = 0

  for child in children {
    let child_str = render_with_width(child, max_width)
    let lines = child_str.split("\n").to_array()
    let string_lines : Array[String] = []
    for line in lines {
      let line_str = line.to_string()
      string_lines.push(line_str)
      let w = @styles.display_width(line_str)
      if w > total_width {
        total_width = w
      }
    }
    rendered.push(string_lines)
  }

  // 水平拼接
  let result_lines : Array[String] = []
  let gap_str = " ".repeat(props.gap)
  let mut max_lines = 0

  for lines in rendered {
    if lines.length() > max_lines {
      max_lines = lines.length()
    }
  }

  let mut i = 0
  while i < max_lines {
    let mut row = ""
    let mut j = 0
    for lines in rendered {
      if j > 0 {
        row = row + gap_str
      }
      if i < lines.length() {
        row = row + lines[i]
      } else {
        row = row + "" // 空行
      }
      j = j + 1
    }
    result_lines.push(row)
    i = i + 1
  }

  result_lines.iter().join("\n")
}

///|
/// 渲染垂直布局
fn render_column(
  props : ColumnProps,
  children : Array[Element],
  max_width : Int,
) -> String {
  if children.length() == 0 {
    return ""
  }

  let mut result = ""
  let gap_str = "\n".repeat(props.gap + 1)
  let mut first = true

  for child in children {
    if !first {
      result = result + gap_str
    }
    result = result + render_with_width(child, max_width)
    first = false
  }

  result
}

///|
/// 渲染空白
fn render_spacer(width : Int, height : Int) -> String {
  let mut result = ""

  // 空白行
  let mut i = 0
  while i < height {
    if i > 0 {
      result = result + "\n"
    }
    result = result + " ".repeat(width)
    i = i + 1
  }

  result
}

///|
/// 文本对齐
fn align_text(text : String, width : Int, align : Align) -> String {
  let text_width = @styles.display_width(text)
  if text_width >= width {
    return text
  }

  let padding = width - text_width

  match align {
    Align::Left => text + " ".repeat(padding)
    Align::Center => {
      let left = padding / 2
      let right = padding - left
      " ".repeat(left) + text + " ".repeat(right)
    }
    Align::Right => " ".repeat(padding) + text
  }
}

///|
/// 渲染弹窗
fn render_modal(
  props : ModalProps,
  children : Array[Element],
  _max_width : Int,
) -> String {
  let width = props.width
  let inner_width = width - 2

  // 根据类型选择颜色
  let (title_color, border_style) = match props.modal_type {
    ModalType::Info => (@types.Color::Cyan, "─")
    ModalType::Warning => (@types.Color::Yellow, "═")
    ModalType::Error => (@types.Color::Red, "═")
    ModalType::Confirm => (@types.Color::Green, "─")
  }

  let mut result = ""

  // 顶部边框
  let title_style = @types.Style::new().bold().fg(title_color)
  let title_text = match props.modal_type {
    ModalType::Info => " INFO "
    ModalType::Warning => " WARNING "
    ModalType::Error => " ERROR "
    ModalType::Confirm => " CONFIRM "
  }
  let full_title = if props.title.length() > 0 {
    title_text + props.title + " "
  } else {
    title_text
  }
  let title_len = @styles.display_width(full_title)
  let h_count = inner_width - title_len

  result = result +
    @styles.render_styled_text(
      "┌\{border_style.repeat(h_count / 2)}\{full_title}\{border_style.repeat(h_count - h_count / 2)}┐",
      title_style,
    ) +
    "\n"

  // 渲染子元素内容
  let content_lines : Array[String] = []
  for child in children {
    let child_render = render_with_width(child, inner_width)
    let lines = child_render.split("\n").to_array()
    for line in lines {
      content_lines.push(line.to_string())
    }
  }

  // 内容行
  for line in content_lines {
    let aligned = align_text(line, inner_width, Align::Left)
    result = result + "│\{aligned}│\n"
  }

  // 底部边框
  result = result + "└\{border_style.repeat(inner_width)}┘"

  // 如果是确认框，添加按钮提示
  match props.modal_type {
    ModalType::Confirm => {
      result = result + "\n"
      let btn_style = @types.Style::new().fg(@types.Color::BrightBlack)
      result = result +
        @styles.render_styled_text("  [Enter] 确认  [Esc] 取消", btn_style)
    }
    _ =>
      if props.show_close {
        result = result + "\n"
        let btn_style = @types.Style::new().fg(@types.Color::BrightBlack)
        result = result +
          @styles.render_styled_text("  按 Esc 或 Enter 关闭", btn_style)
      }
  }

  result
}

///|
/// 渲染加载指示器
fn render_spinner(props : SpinnerProps) -> String {
  let frame_char = props.get_frame_char()
  let text = if props.text.length() > 0 { " " + props.text } else { "" }
  @styles.render_styled_text(frame_char + text, props.style)
}
