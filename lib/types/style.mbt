// style.mbt - 样式类型定义

///|
/// 颜色枚举
pub(all) enum Color {
  /// 默认颜色
  Default
  /// 基础颜色
  Black
  Red
  Green
  Yellow
  Blue
  Magenta
  Cyan
  White
  /// 亮色
  BrightBlack
  BrightRed
  BrightGreen
  BrightYellow
  BrightBlue
  BrightMagenta
  BrightCyan
  BrightWhite
  /// 256 色
  Index(Int)
  /// RGB 真彩色
  RGB(Int, Int, Int)
}

///|
/// 文本样式
pub struct Style {
  /// 前景色
  fg : Color?
  /// 背景色
  bg : Color?
  /// 加粗
  bold : Bool
  /// 下划线
  underline : Bool
  /// 斜体
  italic : Bool
  /// 反色
  reverse : Bool
  /// 暗淡
  dim : Bool
  /// 闪烁
  blink : Bool
}

///|
/// 创建默认样式
pub fn Style::new() -> Style {
  {
    fg: None,
    bg: None,
    bold: false,
    underline: false,
    italic: false,
    reverse: false,
    dim: false,
    blink: false,
  }
}

///|
/// 设置前景色
pub fn Style::fg(self : Style, color : Color) -> Style {
  { ..self, fg: Some(color) }
}

///|
/// 设置背景色
pub fn Style::bg(self : Style, color : Color) -> Style {
  { ..self, bg: Some(color) }
}

///|
/// 设置加粗
pub fn Style::bold(self : Style) -> Style {
  { ..self, bold: true }
}

///|
/// 设置下划线
pub fn Style::underline(self : Style) -> Style {
  { ..self, underline: true }
}

///|
/// 设置斜体
pub fn Style::italic(self : Style) -> Style {
  { ..self, italic: true }
}

///|
/// 设置反色
pub fn Style::reverse(self : Style) -> Style {
  { ..self, reverse: true }
}

///|
/// 设置暗淡
pub fn Style::dim(self : Style) -> Style {
  { ..self, dim: true }
}

///|
/// 合并样式（other 覆盖 self）
pub fn Style::merge(self : Style, other : Style) -> Style {
  {
    fg: match other.fg {
      Some(c) => Some(c)
      None => self.fg
    },
    bg: match other.bg {
      Some(c) => Some(c)
      None => self.bg
    },
    bold: self.bold || other.bold,
    underline: self.underline || other.underline,
    italic: self.italic || other.italic,
    reverse: self.reverse || other.reverse,
    dim: self.dim || other.dim,
    blink: self.blink || other.blink,
  }
}

///|
/// 对齐方式
pub(all) enum Align {
  /// 左对齐
  Left
  /// 居中
  Center
  /// 右对齐
  Right
}

///|
/// 布局方向
pub(all) enum Direction {
  /// 水平排列
  Horizontal
  /// 垂直排列
  Vertical
}
