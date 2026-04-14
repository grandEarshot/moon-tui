// Props 类型定义 - Widget 属性配置

///|
/// 边框样式
pub enum BorderStyle {
  /// 单线
  Single
}

///|
/// BoxProps - 边框容器属性
pub struct BoxProps {
  title : String?
  border : Bool
  border_style : BorderStyle
  padding : Int
  /// 宽度（None 表示自动）
  width : Int?
  /// 高度（None 表示自动）
  height : Int?
  /// 内容水平对齐
  align : Align
  /// 内容垂直对齐
  valign : VAlign
}

///|
/// 创建默认 BoxProps
pub fn BoxProps::new() -> BoxProps {
  {
    title: None,
    border: true,
    border_style: BorderStyle::Single,
    padding: 0,
    width: None,
    height: None,
    align: Align::Left,
    valign: VAlign::Top,
  }
}

///|
/// 设置标题
pub fn BoxProps::with_title(self : BoxProps, title : String) -> BoxProps {
  { ..self, title: Some(title) }
}

///|
/// 设置是否显示边框
pub fn BoxProps::with_border(self : BoxProps, border : Bool) -> BoxProps {
  { ..self, border, }
}

///|
/// 设置宽度
pub fn BoxProps::with_width(self : BoxProps, width : Int) -> BoxProps {
  { ..self, width: Some(width) }
}

///|
/// 设置高度
pub fn BoxProps::with_height(self : BoxProps, height : Int) -> BoxProps {
  { ..self, height: Some(height) }
}

///|
/// 设置水平对齐
pub fn BoxProps::with_align(self : BoxProps, align : Align) -> BoxProps {
  { ..self, align, }
}

///|
/// 设置垂直对齐
pub fn BoxProps::with_valign(self : BoxProps, valign : VAlign) -> BoxProps {
  { ..self, valign, }
}

///|
/// 设置内边距
pub fn BoxProps::with_padding(self : BoxProps, padding : Int) -> BoxProps {
  { ..self, padding, }
}

///|
/// 垂直对齐
pub(all) enum VAlign {
  Top
  Middle
  Bottom
}

///|
/// ListProps - 列表属性
pub struct ListProps {
  selected : Int?
  max_height : Int?
}

///|
/// 创建默认 ListProps
pub fn ListProps::new() -> ListProps {
  { selected: None, max_height: None }
}

///|
/// 设置选中项
pub fn ListProps::with_selected(self : ListProps, index : Int) -> ListProps {
  { ..self, selected: Some(index) }
}

///|
/// InputProps - 输入框属性
pub struct InputProps {
  value : String
  placeholder : String
  focused : Bool
  cursor_pos : Int
  max_length : Int?
  history : Array[String]
  history_index : Int?
  history_draft : String
}

///|
/// 创建默认 InputProps
pub fn InputProps::new() -> InputProps {
  {
    value: "",
    placeholder: "",
    focused: false,
    cursor_pos: 0,
    max_length: None,
    history: [],
    history_index: None,
    history_draft: "",
  }
}

///|
/// 设置值
pub fn InputProps::with_value(self : InputProps, value : String) -> InputProps {
  let limited = limit_input_text(value, self.max_length)
  let cursor_pos = limited.length()
  { ..self, value: limited, cursor_pos, history_index: None, history_draft: "" }
}

///|
/// 设置聚焦状态
pub fn InputProps::with_focused(
  self : InputProps,
  focused : Bool,
) -> InputProps {
  { ..self, focused, }
}

///|
/// 设置占位符
pub fn InputProps::with_placeholder(
  self : InputProps,
  placeholder : String,
) -> InputProps {
  { ..self, placeholder, }
}

///|
/// 设置光标位置
pub fn InputProps::with_cursor(
  self : InputProps,
  cursor_pos : Int,
) -> InputProps {
  { ..self, cursor_pos: clamp_input_cursor(self.value, cursor_pos) }
}

///|
/// 设置最大长度
pub fn InputProps::with_max_length(
  self : InputProps,
  max_length : Int,
) -> InputProps {
  let limited = limit_input_text(self.value, Some(max_length))
  let cursor_pos = clamp_input_cursor(limited, self.cursor_pos)
  { ..self, value: limited, cursor_pos, max_length: Some(max_length) }
}

///|
/// 设置历史记录
pub fn InputProps::with_history(
  self : InputProps,
  history : Array[String],
) -> InputProps {
  { ..self, history, history_index: None, history_draft: "" }
}

///|
/// 插入文本
pub fn InputProps::insert_text(self : InputProps, text : String) -> InputProps {
  if text.length() == 0 {
    return self
  }

  let cursor = clamp_input_cursor(self.value, self.cursor_pos)
  let available = match self.max_length {
    Some(max_length) => max_length - self.value.length()
    None => text.length()
  }

  if available <= 0 {
    return self
  }

  let insert = if text.length() > available {
    text[:available].to_string()
  } else {
    text
  }

  let value = self.value[:cursor].to_string() +
    insert +
    self.value[cursor:].to_string()
  {
    ..self,
    value,
    cursor_pos: cursor + insert.length(),
    history_index: None,
    history_draft: "",
  }
}

///|
/// 删除光标前一个字符
pub fn InputProps::backspace(self : InputProps) -> InputProps {
  let cursor = clamp_input_cursor(self.value, self.cursor_pos)
  if cursor == 0 {
    return self
  }

  let value = self.value[:cursor - 1].to_string() +
    self.value[cursor:].to_string()
  {
    ..self,
    value,
    cursor_pos: cursor - 1,
    history_index: None,
    history_draft: "",
  }
}

///|
/// 删除光标所在字符
pub fn InputProps::delete(self : InputProps) -> InputProps {
  let cursor = clamp_input_cursor(self.value, self.cursor_pos)
  if cursor >= self.value.length() {
    return self
  }

  let value = self.value[:cursor].to_string() +
    self.value[cursor + 1:].to_string()
  { ..self, value, cursor_pos: cursor, history_index: None, history_draft: "" }
}

///|
/// 光标左移
pub fn InputProps::move_cursor_left(self : InputProps) -> InputProps {
  let cursor = clamp_input_cursor(self.value, self.cursor_pos)
  if cursor == 0 {
    self
  } else {
    { ..self, cursor_pos: cursor - 1 }
  }
}

///|
/// 光标右移
pub fn InputProps::move_cursor_right(self : InputProps) -> InputProps {
  let cursor = clamp_input_cursor(self.value, self.cursor_pos)
  if cursor >= self.value.length() {
    self
  } else {
    { ..self, cursor_pos: cursor + 1 }
  }
}

///|
/// 光标移动到开头
pub fn InputProps::move_cursor_home(self : InputProps) -> InputProps {
  { ..self, cursor_pos: 0 }
}

///|
/// 光标移动到结尾
pub fn InputProps::move_cursor_end(self : InputProps) -> InputProps {
  { ..self, cursor_pos: self.value.length() }
}

///|
/// 清空输入
pub fn InputProps::clear(self : InputProps) -> InputProps {
  { ..self, value: "", cursor_pos: 0, history_index: None, history_draft: "" }
}

///|
/// 提交当前输入并加入历史
pub fn InputProps::commit(self : InputProps) -> InputProps {
  let history = self.history
  if self.value.length() > 0 &&
    (history.length() == 0 || history[history.length() - 1] != self.value) {
    history.push(self.value)
  }
  {
    ..self,
    value: "",
    cursor_pos: 0,
    history,
    history_index: None,
    history_draft: "",
  }
}

///|
/// 浏览上一条历史
pub fn InputProps::history_prev(self : InputProps) -> InputProps {
  let history_len = self.history.length()
  if history_len == 0 {
    return self
  }

  let (next_index, draft) = match self.history_index {
    Some(index) => (if index > 0 { index - 1 } else { 0 }, self.history_draft)
    None => (history_len - 1, self.value)
  }
  let value = self.history[next_index]
  {
    ..self,
    value,
    cursor_pos: value.length(),
    history_index: Some(next_index),
    history_draft: draft,
  }
}

///|
/// 浏览下一条历史
pub fn InputProps::history_next(self : InputProps) -> InputProps {
  match self.history_index {
    None => self
    Some(index) =>
      if index + 1 < self.history.length() {
        let next_index = index + 1
        let value = self.history[next_index]
        {
          ..self,
          value,
          cursor_pos: value.length(),
          history_index: Some(next_index),
        }
      } else {
        let value = self.history_draft
        {
          ..self,
          value,
          cursor_pos: value.length(),
          history_index: None,
          history_draft: "",
        }
      }
  }
}

///|
fn clamp_input_cursor(value : String, cursor_pos : Int) -> Int {
  if cursor_pos < 0 {
    0
  } else if cursor_pos > value.length() {
    value.length()
  } else {
    cursor_pos
  }
}

///|
fn limit_input_text(value : String, max_length : Int?) -> String {
  match max_length {
    Some(limit) =>
      if limit <= 0 {
        ""
      } else if value.length() > limit {
        value[:limit].to_string()
      } else {
        value
      }
    None => value
  }
}
