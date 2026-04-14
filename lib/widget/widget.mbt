// widget.mbt - Widget 渲染实现

///|
type ProgressBarProps = @types.ProgressBarProps

///|
type TableProps = @types.TableProps

///|
type TableRow = @types.TableRow

///|
type SelectProps = @types.SelectProps

///|
type ScrollableProps = @types.ScrollableProps

///|
type Style = @types.Style

///|
type Element = @types.Element

///|
/// 渲染进度条
pub fn render_progress_bar(props : ProgressBarProps) -> String {
  let width = props.width
  let filled = Double::to_int(props.progress * Double::from_int(width))

  let filled_str = props.filled_char.repeat(filled)
  let empty_str = props.empty_char.repeat(width - filled)

  let mut bar = filled_str + empty_str

  // 添加百分比
  if props.show_percent {
    let percent = Double::to_int(props.progress * 100.0)
    let label = " \{percent}%"
    bar = bar + label
  }

  // 应用颜色
  match props.fg {
    Some(c) => @styles.render_styled_text(bar, Style::new().fg(c))
    None => bar
  }
}

///|
/// 渲染表格
pub fn render_table(props : TableProps, rows : Array[TableRow]) -> String {
  let mut result = ""
  let columns = props.columns
  let col_count = columns.length()

  // 渲染表头
  if props.headers.length() > 0 {
    let mut header_line = ""
    let mut i = 0
    while i < col_count && i < props.headers.length() {
      let col_width = if i < columns.length() { columns[i] } else { 10 }
      let header = if i < props.headers.length() {
        props.headers[i]
      } else {
        ""
      }
      let padded = pad_cell(header, col_width)
      header_line = header_line + padded + " "
      i = i + 1
    }
    let header_style = Style::new().bold()
    result = result +
      @styles.render_styled_text(header_line, header_style) +
      "\n"

    // 分隔线
    let mut separator = ""
    let mut j = 0
    while j < col_count {
      let col_width = if j < columns.length() { columns[j] } else { 10 }
      separator = separator + "-".repeat(col_width) + " "
      j = j + 1
    }
    result = result + separator + "\n"
  }

  // 计算可见范围（滚动）
  let total_rows = rows.length()
  let max_display = match props.max_rows {
    Some(m) => m
    None => total_rows
  }

  let start = props.scroll_offset
  let end = if start + max_display > total_rows {
    total_rows
  } else {
    start + max_display
  }

  // 渲染数据行
  let mut row_idx = start
  while row_idx < end {
    let row = rows[row_idx]
    let mut line = ""

    // 高亮选中行
    let is_selected = match props.selected {
      Some(s) if s == row_idx => true
      _ => false
    }

    // 行号前缀
    line = line + (if is_selected { "> " } else { "  " })

    let mut col_idx = 0
    while col_idx < col_count && col_idx < row.cells.length() {
      let col_width = if col_idx < columns.length() {
        columns[col_idx]
      } else {
        10
      }
      let cell = if col_idx < row.cells.length() {
        row.cells[col_idx]
      } else {
        ""
      }
      let padded = pad_cell(cell, col_width)
      line = line + padded + " "
      col_idx = col_idx + 1
    }

    if is_selected {
      result = result +
        @styles.render_styled_text(line, Style::new().reverse()) +
        "\n"
    } else {
      result = result + line + "\n"
    }

    row_idx = row_idx + 1
  }

  // 滚动提示
  if total_rows > max_display {
    let info = "[Showing \{start + 1}-\{end} of \{total_rows}]"
    result = result + info
  }

  result
}

///|
/// 渲染选择器
pub fn render_select(props : SelectProps) -> String {
  let mut result = ""

  if props.expanded {
    // 展开状态：显示所有选项
    let max_show = match props.max_height {
      Some(h) => h
      None => props.options.length()
    }

    let mut i = 0
    while i < props.options.length() && i < max_show {
      let opt = props.options[i]
      if i == props.selected {
        result = result +
          "> " +
          @styles.render_styled_text(opt, Style::new().reverse()) +
          "\n"
      } else {
        result = result + "  \{opt}\n"
      }
      i = i + 1
    }

    // 更多提示
    if props.options.length() > max_show {
      let more = props.options.length() - max_show
      result = result + "  ... and \{more} more\n"
    }

    result = result + "  [Esc to close]"
  } else {
    // 折叠状态：只显示当前选中
    let selected_text = if props.options.length() > 0 &&
      props.selected < props.options.length() {
      props.options[props.selected]
    } else {
      props.placeholder
    }
    result = "\{selected_text} ▼"
  }

  result
}

///|
/// 渲染可滚动容器
pub fn render_scrollable(
  props : ScrollableProps,
  children : Array[Element],
  render_fn : (Element) -> String,
) -> String {
  // 先渲染所有子元素
  let all_content : Array[String] = []
  for child in children {
    let child_render = render_fn(child)
    let lines = child_render.split("\n").to_array()
    for line in lines {
      all_content.push(line.to_string())
    }
  }

  let total_lines = all_content.length()
  let viewport = props.viewport_height

  let offset = props.resolve_offset(total_lines)
  let result_lines : Array[String] = []

  // 渲染可视区域
  let mut i = 0
  while i < viewport && offset + i < total_lines {
    let line = all_content[offset + i]
    let line_num = offset + i + 1

    if props.show_scrollbar {
      // 计算滚动条位置
      let scroll_indicator = if total_lines <= viewport {
        " "
      } else if line_num - 1 == offset {
        "▲"
      } else if line_num - 1 == offset + viewport - 1 {
        "▼"
      } else {
        // 计算当前位置是否是滚动条滑块
        let progress = Double::from_int(line_num - 1) /
          Double::from_int(total_lines)
        let thumb_pos = Double::to_int(progress * Double::from_int(viewport))
        if line_num - 1 - offset == thumb_pos {
          "█"
        } else {
          "│"
        }
      }
      result_lines.push(line + " " + scroll_indicator)
    } else {
      result_lines.push(line)
    }
    i = i + 1
  }

  // 填充空白行
  while i < viewport {
    if props.show_scrollbar {
      result_lines.push("  │")
    } else {
      result_lines.push("")
    }
    i = i + 1
  }

  result_lines.iter().join("\n")
}

///|
/// 填充单元格
fn pad_cell(text : String, width : Int) -> String {
  let text_width = @styles.display_width(text)
  if text_width >= width {
    text
  } else {
    text + " ".repeat(width - text_width)
  }
}
