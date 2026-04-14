// Key 类型定义 - 键盘按键枚举

///|
/// Key 枚举表示所有可能的按键输入
pub(all) enum Key {
  /// 普通字符
  Char(Char)
  /// UTF-8 多字节字符（如中文）
  Utf8(String)
  /// 回车键
  Enter
  /// Tab 键
  Tab
  /// 退格键
  Backspace
  /// Delete 键
  Delete
  /// Escape 键
  Escape
  /// 方向键
  Up
  Down
  Left
  Right
  /// 导航键
  Home
  End
  PageUp
  PageDown
  /// 功能键 F1-F12
  F(Int)
  /// Ctrl 组合键
  Ctrl(Key)
  /// Alt 组合键
  Alt(Key)
  /// Shift 组合键
  Shift(Key)
  /// 未知按键序列
  Unknown(String)
}

///|
/// 检查是否是退出键（Escape 或 Ctrl+C 或 q）
pub fn Key::is_quit(self : Key) -> Bool {
  match self {
    Key::Escape => true
    Key::Ctrl(Key::Char('c')) => true
    Key::Char('q') => true
    Key::Char('Q') => true
    _ => false
  }
}

///|
/// 检查是否是确认键（Enter）
pub fn Key::is_confirm(self : Key) -> Bool {
  match self {
    Key::Enter => true
    _ => false
  }
}

///|
/// 检查是否是导航键
pub fn Key::is_navigation(self : Key) -> Bool {
  match self {
    Key::Up
    | Key::Down
    | Key::Left
    | Key::Right
    | Key::Home
    | Key::End
    | Key::PageUp
    | Key::PageDown => true
    _ => false
  }
}

///|
/// 检查是否是 Ctrl 组合键
pub fn Key::is_ctrl(self : Key) -> Bool {
  match self {
    Key::Ctrl(_) => true
    _ => false
  }
}

///|
/// 获取 Ctrl 修饰的字符
pub fn Key::ctrl_char(self : Key) -> Char? {
  match self {
    Key::Ctrl(Key::Char(c)) => Some(c)
    _ => None
  }
}
