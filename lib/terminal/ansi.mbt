// ansi.mbt - ANSI 转义序列常量和生成函数

///|
/// ANSI 转义序列前缀
pub const ESC : String = "\u001b"

///|
/// 进入 alternate screen buffer
pub fn enter_alt_screen() -> String {
  "\u001b[?1049h"
}

///|
/// 退出 alternate screen buffer
pub fn exit_alt_screen() -> String {
  "\u001b[?1049l"
}

///|
/// 禁用所有鼠标模式
pub fn disable_mouse() -> String {
  "\u001b[?1000l\u001b[?1002l\u001b[?1003l\u001b[?1006l"
}

///|
/// 禁用应用程序光标键模式 (DECCKM)
/// 鼠标滚轮在 alternate screen 中会发送 ESC O A/B
pub fn disable_decckm() -> String {
  "\u001b[?1l"
}

///|
/// 启用 bracketed paste 模式
pub fn enable_bracketed_paste() -> String {
  "\u001b[?2004h"
}

///|
/// 禁用 bracketed paste 模式
pub fn disable_bracketed_paste() -> String {
  "\u001b[?2004l"
}

///|
/// 光标控制
pub fn cursor_home() -> String {
  "\u001b[H"
}

///|
/// 清屏并移动光标到左上角
pub fn clear_screen_and_home() -> String {
  "\u001b[2J\u001b[H"
}

///|
pub fn cursor_up(n : Int) -> String {
  "\u001b[\{n}A"
}

///|
pub fn cursor_down(n : Int) -> String {
  "\u001b[\{n}B"
}

///|
pub fn cursor_forward(n : Int) -> String {
  "\u001b[\{n}C"
}

///|
pub fn cursor_back(n : Int) -> String {
  "\u001b[\{n}D"
}

///|
pub fn cursor_position(row : Int, col : Int) -> String {
  "\u001b[\{row};\{col}H"
}

///|
pub fn cursor_save() -> String {
  "\u001b[s"
}

///|
pub fn cursor_restore() -> String {
  "\u001b[u"
}

///|
pub fn cursor_show() -> String {
  "\u001b[?25h"
}

///|
pub fn cursor_hide() -> String {
  "\u001b[?25l"
}

///|
/// 屏幕控制
pub fn clear_screen() -> String {
  "\u001b[2J"
}

///|
pub fn clear_line() -> String {
  "\u001b[2K"
}

///|
pub fn clear_line_from_cursor() -> String {
  "\u001b[0K"
}

///|
pub fn clear_line_to_cursor() -> String {
  "\u001b[1K"
}

///|
/// 样式控制
pub fn reset() -> String {
  "\u001b[0m"
}

///|
pub fn bold() -> String {
  "\u001b[1m"
}

///|
pub fn dim() -> String {
  "\u001b[2m"
}

///|
pub fn underline() -> String {
  "\u001b[4m"
}

///|
pub fn italic() -> String {
  "\u001b[3m"
}

///|
pub fn reverse() -> String {
  "\u001b[7m"
}

///|
/// 颜色控制（前景色）
pub fn fg_color(color : Int) -> String {
  "\u001b[38;5;\{color}m"
}

///|
pub fn fg_rgb(r : Int, g : Int, b : Int) -> String {
  "\u001b[38;2;\{r};\{g};\{b}m"
}

///|
pub fn fg_black() -> String {
  "\u001b[30m"
}

///|
pub fn fg_red() -> String {
  "\u001b[31m"
}

///|
pub fn fg_green() -> String {
  "\u001b[32m"
}

///|
pub fn fg_yellow() -> String {
  "\u001b[33m"
}

///|
pub fn fg_blue() -> String {
  "\u001b[34m"
}

///|
pub fn fg_magenta() -> String {
  "\u001b[35m"
}

///|
pub fn fg_cyan() -> String {
  "\u001b[36m"
}

///|
pub fn fg_white() -> String {
  "\u001b[37m"
}

///|
pub fn fg_bright_black() -> String {
  "\u001b[90m"
}

///|
pub fn fg_bright_red() -> String {
  "\u001b[91m"
}

///|
pub fn fg_bright_green() -> String {
  "\u001b[92m"
}

///|
pub fn fg_bright_yellow() -> String {
  "\u001b[93m"
}

///|
pub fn fg_bright_blue() -> String {
  "\u001b[94m"
}

///|
pub fn fg_bright_magenta() -> String {
  "\u001b[95m"
}

///|
pub fn fg_bright_cyan() -> String {
  "\u001b[96m"
}

///|
pub fn fg_bright_white() -> String {
  "\u001b[97m"
}

///|
/// 背景色
pub fn bg_black() -> String {
  "\u001b[40m"
}

///|
pub fn bg_red() -> String {
  "\u001b[41m"
}

///|
pub fn bg_green() -> String {
  "\u001b[42m"
}

///|
pub fn bg_yellow() -> String {
  "\u001b[43m"
}

///|
pub fn bg_blue() -> String {
  "\u001b[44m"
}

///|
pub fn bg_magenta() -> String {
  "\u001b[45m"
}

///|
pub fn bg_cyan() -> String {
  "\u001b[46m"
}

///|
pub fn bg_white() -> String {
  "\u001b[47m"
}

///|
/// 边框字符（单线）
pub fn border_tl() -> String {
  "┌"
} // 左上角

///|
pub fn border_tr() -> String {
  "┐"
} // 右上角

///|
pub fn border_bl() -> String {
  "└"
} // 左下角

///|
pub fn border_br() -> String {
  "┘"
} // 右下角

///|
pub fn border_h() -> String {
  "─"
} // 水平线

///|
pub fn border_v() -> String {
  "│"
} // 垂直线

///|
/// 边框字符（双线）
pub fn border_double_tl() -> String {
  "╔"
}

///|
pub fn border_double_tr() -> String {
  "╗"
}

///|
pub fn border_double_bl() -> String {
  "╚"
}

///|
pub fn border_double_br() -> String {
  "╝"
}

///|
pub fn border_double_h() -> String {
  "═"
}

///|
pub fn border_double_v() -> String {
  "║"
}

///|
/// 边框字符（圆角）
pub fn border_round_tl() -> String {
  "╭"
}

///|
pub fn border_round_tr() -> String {
  "╮"
}

///|
pub fn border_round_bl() -> String {
  "╰"
}

///|
pub fn border_round_br() -> String {
  "╯"
}

///|
/// 写入字符串到 stdout（FFI）
#cfg(any(target="native", target="llvm"))
#borrow(_bytes)
extern "c" fn moonbit_tui_write(_bytes : Bytes) -> Unit = "moonbit_tui_write"

///|
/// 写入字符串到终端
#cfg(any(target="native", target="llvm"))
pub fn write(s : String) -> Unit {
  let bytes = @encoding.encode(s)
  moonbit_tui_write(bytes)
}

///|
#cfg(any(target="wasm", target="wasm-gc", target="js"))
pub fn write(s : String) -> Unit {
  ignore(@encoding.encode(s))
}
