// ansi.mbt - ANSI 样式工具函数

///|
type Color = @types.Color

///|
type Style = @types.Style

///|
/// 前景色转 ANSI
pub fn color_to_fg(color : Color) -> String {
  match color {
    Color::Default => @terminal.reset()
    Color::Black => @terminal.fg_black()
    Color::Red => @terminal.fg_red()
    Color::Green => @terminal.fg_green()
    Color::Yellow => @terminal.fg_yellow()
    Color::Blue => @terminal.fg_blue()
    Color::Magenta => @terminal.fg_magenta()
    Color::Cyan => @terminal.fg_cyan()
    Color::White => @terminal.fg_white()
    Color::BrightBlack => @terminal.fg_bright_black()
    Color::BrightRed => @terminal.fg_bright_red()
    Color::BrightGreen => @terminal.fg_bright_green()
    Color::BrightYellow => @terminal.fg_bright_yellow()
    Color::BrightBlue => @terminal.fg_bright_blue()
    Color::BrightMagenta => @terminal.fg_bright_magenta()
    Color::BrightCyan => @terminal.fg_bright_cyan()
    Color::BrightWhite => @terminal.fg_bright_white()
    Color::Index(i) => @terminal.fg_color(i)
    Color::RGB(r, g, b) => @terminal.fg_rgb(r, g, b)
  }
}

///|
/// 背景色转 ANSI
pub fn color_to_bg(color : Color) -> String {
  match color {
    Color::Default => @terminal.reset()
    Color::Black => @terminal.bg_black()
    Color::Red => @terminal.bg_red()
    Color::Green => @terminal.bg_green()
    Color::Yellow => @terminal.bg_yellow()
    Color::Blue => @terminal.bg_blue()
    Color::Magenta => @terminal.bg_magenta()
    Color::Cyan => @terminal.bg_cyan()
    Color::White => @terminal.bg_white()
    Color::BrightBlack => "\u001b[100m"
    Color::BrightRed => "\u001b[101m"
    Color::BrightGreen => "\u001b[102m"
    Color::BrightYellow => "\u001b[103m"
    Color::BrightBlue => "\u001b[104m"
    Color::BrightMagenta => "\u001b[105m"
    Color::BrightCyan => "\u001b[106m"
    Color::BrightWhite => "\u001b[107m"
    Color::Index(i) => "\u001b[48;5;\{i}m"
    Color::RGB(r, g, b) => "\u001b[48;2;\{r};\{g};\{b}m"
  }
}

///|
/// 渲染带样式的文本
pub fn render_styled_text(s : String, style : Style) -> String {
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
    Some(c) => parts.push(color_to_fg(c))
    None => ignore(())
  }
  match style.bg {
    Some(c) => parts.push(color_to_bg(c))
    None => ignore(())
  }

  // 文本内容
  parts.push(s)

  // 重置样式
  parts.push(@terminal.reset())

  parts.iter().join("")
}

///|
/// 计算显示宽度（忽略 ANSI 转义序列）
pub fn display_width(s : String) -> Int {
  let mut width = 0
  let mut in_escape = false
  let chars = s.iter()

  for c in chars {
    if c == '\u001b' {
      in_escape = true
    } else if in_escape {
      // ANSI 转义序列以字母字符结束
      if (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') {
        in_escape = false
      }
    } else {
      // Box Drawing 字符宽度为 1，中日韩字符宽度为 2
      let code = Char::to_int(c)
      if code >= 0x2500 && code <= 0x257F {
        width = width + 1
      } else if code > 0x7F && (code < 0x2500 || code > 0x257F) {
        width = width + 2
      } else {
        width = width + 1
      }
    }
  }

  width
}

///|
/// 计算单个字符的显示宽度
pub fn char_width(c : Char) -> Int {
  let code = Char::to_int(c)
  if code >= 0x2500 && code <= 0x257F {
    1
  } else if code > 0x7F && (code < 0x2500 || code > 0x257F) {
    2
  } else {
    1
  }
}

///|
/// 文本自动换行
/// max_width: 最大宽度（字符数）
/// 返回换行后的文本
pub fn wrap_text(s : String, max_width : Int) -> String {
  if max_width <= 0 {
    return s
  }

  let lines = s.split("\n").to_array()
  let result_lines : Array[String] = []

  for line in lines {
    let wrapped = wrap_line(line.to_string(), max_width)
    result_lines.push(wrapped)
  }

  result_lines.iter().join("\n")
}

///|
/// 换行单行文本
fn wrap_line(line : String, max_width : Int) -> String {
  if display_width(line) <= max_width {
    return line
  }

  let mut result = ""
  let mut current_line = ""
  let mut current_width = 0
  let mut word = ""
  let mut word_width = 0

  let chars = line.iter().to_array()
  let mut i = 0

  while i < chars.length() {
    let c = chars[i]
    let cw = char_width(c)

    // 空格或换行：单词结束
    if c == ' ' || c == '\t' {
      // 先尝试添加当前单词
      if current_width + word_width <= max_width {
        current_line = current_line + word
        current_width = current_width + word_width
      } else if word_width > 0 {
        // 单词太长，需要换行
        if current_line.length() > 0 {
          result = result + current_line + "\n"
        }
        current_line = word
        current_width = word_width
      }

      // 添加空格
      if current_width + cw <= max_width {
        current_line = current_line + Char::to_string(c)
        current_width = current_width + cw
      } else {
        // 空格导致换行
        result = result + current_line + "\n"
        current_line = ""
        current_width = 0
      }

      word = ""
      word_width = 0
    } else {
      // 非空格字符：添加到当前单词
      word = word + Char::to_string(c)
      word_width = word_width + cw

      // 检查单词是否超过行宽（强制换行）
      if word_width > max_width {
        // 当前单词已经太长，需要强制分割
        if current_line.length() > 0 {
          result = result + current_line + "\n"
        }
        result = result + word + "\n"
        current_line = ""
        current_width = 0
        word = ""
        word_width = 0
      }
    }

    i = i + 1
  }

  // 处理最后一个单词
  if word_width > 0 {
    if current_width + word_width <= max_width {
      current_line = current_line + word
    } else {
      if current_line.length() > 0 {
        result = result + current_line + "\n"
      }
      current_line = word
    }
  }

  result = result + current_line
  result
}
