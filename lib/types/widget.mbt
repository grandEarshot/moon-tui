// widget.mbt - 更多 Widget 类型定义

///|
/// ProgressBarProps - 进度条属性
pub struct ProgressBarProps {
  /// 当前进度 (0.0 - 1.0)
  progress : Double
  /// 总宽度（字符数）
  width : Int
  /// 已完成字符
  filled_char : String
  /// 未完成字符
  empty_char : String
  /// 是否显示百分比
  show_percent : Bool
  /// 前景色
  fg : Color?
  /// 背景色
  bg : Color?
}

///|
/// 创建默认进度条
pub fn ProgressBarProps::new() -> ProgressBarProps {
  {
    progress: 0.0,
    width: 30,
    filled_char: "█",
    empty_char: "░",
    show_percent: true,
    fg: None,
    bg: None,
  }
}

///|
/// 设置进度
pub fn ProgressBarProps::with_progress(
  self : ProgressBarProps,
  progress : Double,
) -> ProgressBarProps {
  let p = if progress < 0.0 {
    0.0
  } else if progress > 1.0 {
    1.0
  } else {
    progress
  }
  { ..self, progress: p }
}

///|
/// 设置宽度
pub fn ProgressBarProps::with_width(
  self : ProgressBarProps,
  width : Int,
) -> ProgressBarProps {
  { ..self, width, }
}

///|
/// 设置填充字符
pub fn ProgressBarProps::with_chars(
  self : ProgressBarProps,
  filled : String,
  empty : String,
) -> ProgressBarProps {
  { ..self, filled_char: filled, empty_char: empty }
}

///|
/// 设置颜色
pub fn ProgressBarProps::with_color(
  self : ProgressBarProps,
  fg : Color,
) -> ProgressBarProps {
  { ..self, fg: Some(fg) }
}

///|
/// TableProps - 表格属性
pub struct TableProps {
  /// 列宽配置
  columns : Array[Int]
  /// 表头
  headers : Array[String]
  /// 当前行（用于高亮）
  selected : Int?
  /// 显示起始行（用于滚动）
  scroll_offset : Int
  /// 最大显示行数
  max_rows : Int?
}

///|
/// 创建默认表格属性
pub fn TableProps::new() -> TableProps {
  { columns: [], headers: [], selected: None, scroll_offset: 0, max_rows: None }
}

///|
/// 设置列配置
pub fn TableProps::with_columns(
  self : TableProps,
  columns : Array[Int],
) -> TableProps {
  { ..self, columns, }
}

///|
/// 设置表头
pub fn TableProps::with_headers(
  self : TableProps,
  headers : Array[String],
) -> TableProps {
  { ..self, headers, }
}

///|
/// 设置选中行
pub fn TableProps::with_selected(self : TableProps, row : Int) -> TableProps {
  { ..self, selected: Some(row) }
}

///|
/// 设置滚动偏移
pub fn TableProps::with_scroll(self : TableProps, offset : Int) -> TableProps {
  { ..self, scroll_offset: offset }
}

///|
/// 设置最大行数
pub fn TableProps::with_max_rows(self : TableProps, max : Int) -> TableProps {
  { ..self, max_rows: Some(max) }
}

///|
/// TableRow - 表格行
pub struct TableRow {
  cells : Array[String]
}

///|
/// 创建表格行
pub fn table_row(cells : Array[String]) -> TableRow {
  { cells, }
}

///|
/// SelectProps - 选择器属性
pub struct SelectProps {
  /// 选项列表
  options : Array[String]
  /// 当前选中索引
  selected : Int
  /// 是否展开
  expanded : Bool
  /// 占位符
  placeholder : String
  /// 最大显示项数
  max_height : Int?
}

///|
/// 创建默认选择器
pub fn SelectProps::new() -> SelectProps {
  {
    options: [],
    selected: 0,
    expanded: false,
    placeholder: "Select...",
    max_height: None,
  }
}

///|
/// 设置选项
pub fn SelectProps::with_options(
  self : SelectProps,
  options : Array[String],
) -> SelectProps {
  { ..self, options, }
}

///|
/// 设置选中项
pub fn SelectProps::with_selected(
  self : SelectProps,
  index : Int,
) -> SelectProps {
  { ..self, selected: index }
}

///|
/// 设置展开状态
pub fn SelectProps::with_expanded(
  self : SelectProps,
  expanded : Bool,
) -> SelectProps {
  { ..self, expanded, }
}

///|
/// 设置最大高度
pub fn SelectProps::with_max_height(
  self : SelectProps,
  height : Int,
) -> SelectProps {
  { ..self, max_height: Some(height) }
}

///|
/// ScrollableProps - 可滚动容器属性
pub struct ScrollableProps {
  /// 可视区域高度
  viewport_height : Int
  /// 当前滚动偏移
  offset : Int
  /// 是否显示滚动条
  show_scrollbar : Bool
  /// 自动滚动到底部（用于流式输出）
  auto_scroll : Bool
  /// 是否继续跟随底部
  follow_tail : Bool
}

///|
/// 创建默认滚动属性
pub fn ScrollableProps::new() -> ScrollableProps {
  {
    viewport_height: 10,
    offset: 0,
    show_scrollbar: true,
    auto_scroll: false,
    follow_tail: true,
  }
}

///|
/// 设置可视高度
pub fn ScrollableProps::with_height(
  self : ScrollableProps,
  height : Int,
) -> ScrollableProps {
  { ..self, viewport_height: height }
}

///|
/// 设置偏移
pub fn ScrollableProps::with_offset(
  self : ScrollableProps,
  offset : Int,
) -> ScrollableProps {
  let next_offset = if offset < 0 { 0 } else { offset }
  { ..self, offset: next_offset, follow_tail: false }
}

///|
/// 设置是否显示滚动条
pub fn ScrollableProps::with_scrollbar(
  self : ScrollableProps,
  show : Bool,
) -> ScrollableProps {
  { ..self, show_scrollbar: show }
}

///|
/// 设置自动滚动
pub fn ScrollableProps::with_auto_scroll(
  self : ScrollableProps,
  auto : Bool,
) -> ScrollableProps {
  {
    ..self,
    auto_scroll: auto,
    follow_tail: if auto {
      true
    } else {
      self.follow_tail
    },
  }
}

///|
/// 设置是否跟随底部
pub fn ScrollableProps::with_follow_tail(
  self : ScrollableProps,
  follow_tail : Bool,
) -> ScrollableProps {
  { ..self, follow_tail, }
}

///|
/// 按行滚动
pub fn ScrollableProps::scroll_by(
  self : ScrollableProps,
  delta : Int,
) -> ScrollableProps {
  let base_offset = if self.offset < 0 { 0 } else { self.offset }
  let next_offset = if base_offset + delta < 0 {
    0
  } else {
    base_offset + delta
  }
  { ..self, offset: next_offset, follow_tail: false }
}

///|
/// 向上翻页
pub fn ScrollableProps::page_up(self : ScrollableProps) -> ScrollableProps {
  let delta = 1 - self.viewport_height
  self.scroll_by(delta)
}

///|
/// 向下翻页
pub fn ScrollableProps::page_down(self : ScrollableProps) -> ScrollableProps {
  let delta = if self.viewport_height > 1 {
    self.viewport_height - 1
  } else {
    1
  }
  self.scroll_by(delta)
}

///|
/// 恢复跟随底部
pub fn ScrollableProps::resume_follow_tail(
  self : ScrollableProps,
) -> ScrollableProps {
  { ..self, follow_tail: true }
}

///|
/// 解析实际滚动偏移
pub fn ScrollableProps::resolve_offset(
  self : ScrollableProps,
  total_lines : Int,
) -> Int {
  let max_offset = scrollable_max_offset(total_lines, self.viewport_height)
  if self.auto_scroll && self.follow_tail {
    max_offset
  } else if self.offset < 0 {
    0
  } else if self.offset > max_offset {
    max_offset
  } else {
    self.offset
  }
}

///|
fn scrollable_max_offset(total_lines : Int, viewport_height : Int) -> Int {
  if total_lines > viewport_height {
    total_lines - viewport_height
  } else {
    0
  }
}

///|
/// TextAreaProps - 多行文本输入属性
pub struct TextAreaProps {
  /// 文本内容（按行存储）
  lines : Array[String]
  /// 光标行（0-based）
  cursor_row : Int
  /// 光标列（0-based）
  cursor_col : Int
  /// 是否聚焦
  focused : Bool
  /// 占位符
  placeholder : String
  /// 最大宽度（用于换行显示，None 表示自动）
  max_width : Int?
  /// 最大行数（用于滚动）
  max_rows : Int?
  /// 滚动偏移
  scroll_offset : Int
}

///|
/// 创建默认 TextArea
pub fn TextAreaProps::new() -> TextAreaProps {
  {
    lines: [""],
    cursor_row: 0,
    cursor_col: 0,
    focused: true,
    placeholder: "",
    max_width: None,
    max_rows: None,
    scroll_offset: 0,
  }
}

///|
/// 设置内容（从字符串）
pub fn TextAreaProps::with_content(
  self : TextAreaProps,
  content : String,
) -> TextAreaProps {
  let lines = content.split("\n").to_array()
  let result_lines : Array[String] = []
  for line in lines {
    result_lines.push(line.to_string())
  }
  { ..self, lines: result_lines }
}

///|
/// 设置光标位置
pub fn TextAreaProps::with_cursor(
  self : TextAreaProps,
  row : Int,
  col : Int,
) -> TextAreaProps {
  let r = if row < 0 {
    0
  } else if row >= self.lines.length() {
    self.lines.length() - 1
  } else {
    row
  }
  let line_len = self.lines[r].length()
  let c = if col < 0 { 0 } else if col > line_len { line_len } else { col }
  { ..self, cursor_row: r, cursor_col: c }
}

///|
/// 设置聚焦状态
pub fn TextAreaProps::with_focused(
  self : TextAreaProps,
  focused : Bool,
) -> TextAreaProps {
  { ..self, focused, }
}

///|
/// 设置占位符
pub fn TextAreaProps::with_placeholder(
  self : TextAreaProps,
  placeholder : String,
) -> TextAreaProps {
  { ..self, placeholder, }
}

///|
/// 设置最大宽度
pub fn TextAreaProps::with_max_width(
  self : TextAreaProps,
  width : Int,
) -> TextAreaProps {
  { ..self, max_width: Some(width) }
}

///|
/// 设置最大行数
pub fn TextAreaProps::with_max_rows(
  self : TextAreaProps,
  rows : Int,
) -> TextAreaProps {
  { ..self, max_rows: Some(rows) }
}

///|
/// 获取文本内容
pub fn TextAreaProps::get_content(self : TextAreaProps) -> String {
  self.lines.iter().join("\n")
}

///|
/// 插入字符
pub fn TextAreaProps::insert_char(
  self : TextAreaProps,
  c : Char,
) -> TextAreaProps {
  if self.lines.length() == 0 {
    return { ..self, lines: [Char::to_string(c)], cursor_col: 1 }
  }

  let new_lines = self.lines
  let row = self.cursor_row
  let col = self.cursor_col
  let line = new_lines[row]

  if c == '\n' {
    // 换行：分割当前行
    let before = line[:col].to_string()
    let after = line[col:].to_string()
    new_lines[row] = before
    new_lines.insert(row + 1, after)
    { ..self, lines: new_lines, cursor_row: row + 1, cursor_col: 0 }
  } else {
    // 插入字符
    let new_line = line[:col].to_string() +
      Char::to_string(c) +
      line[col:].to_string()
    new_lines[row] = new_line
    { ..self, lines: new_lines, cursor_col: col + 1 }
  }
}

///|
/// 删除字符（退格）
pub fn TextAreaProps::backspace(self : TextAreaProps) -> TextAreaProps {
  if self.lines.length() == 0 {
    return self
  }

  let row = self.cursor_row
  let col = self.cursor_col

  if col > 0 {
    // 删除当前行的字符
    let new_lines = self.lines
    let line = new_lines[row]
    let new_line = line[:col - 1].to_string() + line[col:].to_string()
    new_lines[row] = new_line
    { ..self, lines: new_lines, cursor_col: col - 1 }
  } else if row > 0 {
    // 合并到上一行
    let new_lines = self.lines
    let prev_line = new_lines[row - 1]
    let curr_line = new_lines[row]
    let new_col = prev_line.length()
    new_lines[row - 1] = prev_line + curr_line
    ignore(new_lines.remove(row))
    { ..self, lines: new_lines, cursor_row: row - 1, cursor_col: new_col }
  } else {
    self
  }
}

///|
/// 移动光标
pub fn TextAreaProps::move_cursor(
  self : TextAreaProps,
  direction : TextAreaDirection,
) -> TextAreaProps {
  let result = match direction {
    TextAreaDirection::Up =>
      if self.cursor_row > 0 {
        let new_row = self.cursor_row - 1
        let new_col = if self.cursor_col > self.lines[new_row].length() {
          self.lines[new_row].length()
        } else {
          self.cursor_col
        }
        {
          lines: self.lines,
          cursor_row: new_row,
          cursor_col: new_col,
          focused: self.focused,
          placeholder: self.placeholder,
          max_width: self.max_width,
          max_rows: self.max_rows,
          scroll_offset: self.scroll_offset,
        }
      } else {
        self
      }
    TextAreaDirection::Down =>
      if self.cursor_row < self.lines.length() - 1 {
        let new_row = self.cursor_row + 1
        let new_col = if self.cursor_col > self.lines[new_row].length() {
          self.lines[new_row].length()
        } else {
          self.cursor_col
        }
        {
          lines: self.lines,
          cursor_row: new_row,
          cursor_col: new_col,
          focused: self.focused,
          placeholder: self.placeholder,
          max_width: self.max_width,
          max_rows: self.max_rows,
          scroll_offset: self.scroll_offset,
        }
      } else {
        self
      }
    TextAreaDirection::Left =>
      if self.cursor_col > 0 {
        {
          lines: self.lines,
          cursor_row: self.cursor_row,
          cursor_col: self.cursor_col - 1,
          focused: self.focused,
          placeholder: self.placeholder,
          max_width: self.max_width,
          max_rows: self.max_rows,
          scroll_offset: self.scroll_offset,
        }
      } else if self.cursor_row > 0 {
        let new_row = self.cursor_row - 1
        {
          lines: self.lines,
          cursor_row: new_row,
          cursor_col: self.lines[new_row].length(),
          focused: self.focused,
          placeholder: self.placeholder,
          max_width: self.max_width,
          max_rows: self.max_rows,
          scroll_offset: self.scroll_offset,
        }
      } else {
        self
      }
    TextAreaDirection::Right =>
      if self.cursor_col < self.lines[self.cursor_row].length() {
        {
          lines: self.lines,
          cursor_row: self.cursor_row,
          cursor_col: self.cursor_col + 1,
          focused: self.focused,
          placeholder: self.placeholder,
          max_width: self.max_width,
          max_rows: self.max_rows,
          scroll_offset: self.scroll_offset,
        }
      } else if self.cursor_row < self.lines.length() - 1 {
        {
          lines: self.lines,
          cursor_row: self.cursor_row + 1,
          cursor_col: 0,
          focused: self.focused,
          placeholder: self.placeholder,
          max_width: self.max_width,
          max_rows: self.max_rows,
          scroll_offset: self.scroll_offset,
        }
      } else {
        self
      }
  }
  // 自动调整滚动偏移
  result.ensure_cursor_visible()
}

///|
/// 确保光标在可见区域内
pub fn TextAreaProps::ensure_cursor_visible(
  self : TextAreaProps,
) -> TextAreaProps {
  let visible_rows = match self.max_rows {
    Some(r) => r
    None => self.lines.length()
  }

  // 如果光标在可视区域上方
  if self.cursor_row < self.scroll_offset {
    { ..self, scroll_offset: self.cursor_row }
    // 如果光标在可视区域下方
  } else if self.cursor_row >= self.scroll_offset + visible_rows {
    { ..self, scroll_offset: self.cursor_row - visible_rows + 1 }
  } else {
    self
  }
}

///|
/// TextArea 光标移动方向
pub(all) enum TextAreaDirection {
  Up
  Down
  Left
  Right
}

///|
/// ModalProps - 弹窗属性
pub struct ModalProps {
  /// 标题
  title : String
  /// 宽度
  width : Int
  /// 是否显示关闭按钮
  show_close : Bool
  /// 弹窗类型
  modal_type : ModalType
}

///|
/// 弹窗类型
pub enum ModalType {
  /// 普通信息
  Info
  /// 警告
  Warning
  /// 错误
  Error
  /// 确认框
  Confirm
}

///|
/// 创建默认 ModalProps
pub fn ModalProps::new() -> ModalProps {
  { title: "", width: 50, show_close: true, modal_type: ModalType::Info }
}

///|
/// 设置标题
pub fn ModalProps::with_title(self : ModalProps, title : String) -> ModalProps {
  { ..self, title, }
}

///|
/// 设置宽度
pub fn ModalProps::with_width(self : ModalProps, width : Int) -> ModalProps {
  { ..self, width, }
}

///|
/// 设置类型
pub fn ModalProps::with_type(
  self : ModalProps,
  modal_type : ModalType,
) -> ModalProps {
  { ..self, modal_type, }
}

///|
/// 设置是否显示关闭按钮
pub fn ModalProps::with_close(self : ModalProps, show : Bool) -> ModalProps {
  { ..self, show_close: show }
}

///|
/// 创建信息弹窗
pub fn modal_info(title : String, width : Int) -> ModalProps {
  ModalProps::new()
  .with_title(title)
  .with_width(width)
  .with_type(ModalType::Info)
}

///|
/// 创建警告弹窗
pub fn modal_warning(title : String, width : Int) -> ModalProps {
  ModalProps::new()
  .with_title(title)
  .with_width(width)
  .with_type(ModalType::Warning)
}

///|
/// 创建错误弹窗
pub fn modal_error(title : String, width : Int) -> ModalProps {
  ModalProps::new()
  .with_title(title)
  .with_width(width)
  .with_type(ModalType::Error)
}

///|
/// 创建确认弹窗
pub fn modal_confirm(title : String, width : Int) -> ModalProps {
  ModalProps::new()
  .with_title(title)
  .with_width(width)
  .with_type(ModalType::Confirm)
}

///|
/// SpinnerProps - 加载指示器属性
pub struct SpinnerProps {
  /// 样式类型
  spinner_type : SpinnerType
  /// 当前帧（用于动画）
  frame : Int
  /// 提示文字
  text : String
  /// 样式
  style : Style
}

///|
/// Spinner 类型
pub enum SpinnerType {
  /// 经典旋转 |
  Line
  /// 点动画 ...
  Dots
  /// 圆圈旋转
  Circle
  /// 月亮动画
  Moon
  /// 简单横条
  Simple
}

///|
/// 创建默认 Spinner
pub fn SpinnerProps::new() -> SpinnerProps {
  { spinner_type: SpinnerType::Line, frame: 0, text: "", style: Style::new() }
}

///|
/// 创建经典旋转 Spinner
pub fn SpinnerProps::line() -> SpinnerProps {
  SpinnerProps::new().with_type(SpinnerType::Line)
}

///|
/// 创建点动画 Spinner
pub fn SpinnerProps::dots() -> SpinnerProps {
  SpinnerProps::new().with_type(SpinnerType::Dots)
}

///|
/// 创建圆圈 Spinner
pub fn SpinnerProps::circle() -> SpinnerProps {
  SpinnerProps::new().with_type(SpinnerType::Circle)
}

///|
/// 创建月相 Spinner
pub fn SpinnerProps::moon() -> SpinnerProps {
  SpinnerProps::new().with_type(SpinnerType::Moon)
}

///|
/// 创建简单横条 Spinner
pub fn SpinnerProps::simple() -> SpinnerProps {
  SpinnerProps::new().with_type(SpinnerType::Simple)
}

///|
/// 设置类型
pub fn SpinnerProps::with_type(
  self : SpinnerProps,
  t : SpinnerType,
) -> SpinnerProps {
  { ..self, spinner_type: t }
}

///|
/// 设置帧
pub fn SpinnerProps::with_frame(
  self : SpinnerProps,
  frame : Int,
) -> SpinnerProps {
  { ..self, frame, }
}

///|
/// 设置文字
pub fn SpinnerProps::with_text(
  self : SpinnerProps,
  text : String,
) -> SpinnerProps {
  { ..self, text, }
}

///|
/// 设置样式
pub fn SpinnerProps::with_style(
  self : SpinnerProps,
  style : Style,
) -> SpinnerProps {
  { ..self, style, }
}

///|
/// 获取当前帧的字符
pub fn SpinnerProps::get_frame_char(self : SpinnerProps) -> String {
  let frames = match self.spinner_type {
    SpinnerType::Line => ["|", "/", "-", "\\"]
    SpinnerType::Dots =>
      ["⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏"]
    SpinnerType::Circle => ["◜", "◠", "◝", "◞", "◡", "◟"]
    SpinnerType::Moon =>
      ["🌑", "🌒", "🌓", "🌔", "🌕", "🌖", "🌗", "🌘"]
    SpinnerType::Simple => ["-", "=", "≡"]
  }
  let idx = self.frame % frames.length()
  frames[idx]
}
