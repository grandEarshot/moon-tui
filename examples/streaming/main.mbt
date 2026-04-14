// streaming.mbt - 测试流式输出效果（使用定时器自动输出）

///|
/// 应用状态
struct Model {
  output : String
  char_index : Int
  full_text : String
  done : Bool
  auto_mode : Bool
  timer_started : Bool
}

///|
/// 初始化
fn init_model() -> (Model, @core.Cmd) {
  let full_text = "欢迎使用 MoonBit TUI 流式输出演示！\n\n这是一个模拟 AI Agent 输出的效果。\n\n功能特点：\n1. 流式文本显示\n2. 光标指示当前输出位置\n3. 定时器自动输出\n\n按 s 开始自动输出，按 p 暂停，按 r 重置。"

  (
    {
      output: "",
      char_index: 0,
      full_text,
      done: false,
      auto_mode: false,
      timer_started: false,
    },
    @core.none(),
  )
}

///|
/// 更新
fn update(model : Model, msg : @core.Msg) -> (Model, @core.Cmd) {
  match msg {
    @core.Msg::KeyPress(k) =>
      match k {
        @types.Key::Char('s') =>
          // 开始自动输出
          if model.char_index < model.full_text.length() {
            if model.auto_mode {
              (model, @core.none())
            } else if model.timer_started {
              ({ ..model, auto_mode: true }, @core.none())
            } else {
              (
                { ..model, auto_mode: true, timer_started: true },
                @core.every(50, @core.Msg::Tick(1)),
              )
            }
          } else {
            (model, @core.none())
          }
        @types.Key::Char('p') =>
          // 暂停
          ({ ..model, auto_mode: false }, @core.none())
        @types.Key::Char(' ') =>
          // 手动输出一个字符
          add_char(model)
        @types.Key::Char('r') =>
          // 重置
          (
            {
              output: "",
              char_index: 0,
              full_text: model.full_text,
              done: false,
              auto_mode: false,
              timer_started: model.timer_started,
            },
            @core.none(),
          )
        @types.Key::Char('q') | @types.Key::Escape => (model, @core.quit())
        @types.Key::Ctrl(@types.Key::Char('c')) => (model, @core.quit())
        _ => (model, @core.none())
      }
    @core.Msg::Tick(_) =>
      // 定时器触发
      if model.auto_mode && model.char_index < model.full_text.length() {
        let new_model = add_char_inline(model)
        if new_model.done {
          ({ ..new_model, auto_mode: false }, @core.none())
        } else {
          (new_model, @core.none())
        }
      } else {
        ({ ..model, auto_mode: false }, @core.none())
      }
    @core.Msg::Resize(_, _) => (model, @core.none())
  }
}

///|
/// 添加一个字符
fn add_char(model : Model) -> (Model, @core.Cmd) {
  let new_model = add_char_inline(model)
  (new_model, @core.none())
}

///|
/// 添加一个字符（内联版本）
fn add_char_inline(model : Model) -> Model {
  if model.char_index < model.full_text.length() {
    let chars = model.full_text.iter().to_array()
    let c = chars[model.char_index]
    let new_output = model.output + Char::to_string(c)
    let new_index = model.char_index + 1
    let is_done = new_index >= model.full_text.length()
    {
      output: new_output,
      char_index: new_index,
      full_text: model.full_text,
      done: is_done,
      auto_mode: model.auto_mode,
      timer_started: model.timer_started,
    }
  } else {
    model
  }
}

///|
/// 视图
fn view(model : Model) -> @types.Element {
  let title_style = @types.Style::new().bold().fg(@types.Color::Cyan)
  let status_style = @types.Style::new().fg(@types.Color::Green)
  let help_style = @types.Style::new().fg(@types.Color::BrightBlack)

  let children : Array[@types.Element] = []

  children.push(@types.styled("=== 流式输出演示 ===", title_style))
  children.push(@types.spacer(0, 1))

  // 状态指示
  let status = if model.done {
    "输出完成"
  } else if model.auto_mode {
    "正在输出..."
  } else if model.char_index == 0 {
    "按 s 开始"
  } else {
    "已暂停"
  }
  let status_color = if model.done {
    @types.Color::Green
  } else if model.auto_mode {
    @types.Color::Yellow
  } else {
    @types.Color::BrightBlack
  }
  children.push(
    @types.styled("状态: \{status}", @types.Style::new().fg(status_color)),
  )
  children.push(@types.spacer(0, 1))

  // 进度
  let progress = if model.full_text.length() > 0 {
    model.char_index.to_double() / model.full_text.length().to_double()
  } else {
    0.0
  }
  let progress_bar = @types.ProgressBarProps::new()
    .with_progress(progress)
    .with_width(50)
    .with_color(@types.Color::Cyan)
  children.push(@types.progress_bar(progress_bar))
  children.push(@types.spacer(0, 1))

  // 输出内容（使用流式文本）
  let output_style = @types.Style::new().fg(@types.Color::White)
  let output_element = if model.done {
    @types.stream_done(model.output, output_style)
  } else {
    @types.streaming(model.output, output_style)
  }

  let output_box = @types.BoxProps::new().with_title("Output").with_width(60)
  let output_children : Array[@types.Element] = []
  output_children.push(output_element)
  children.push(@types.box_(output_box, output_children))

  children.push(@types.spacer(0, 1))

  // 统计
  children.push(
    @types.styled(
      "字符: \{model.char_index} / \{model.full_text.length()}",
      status_style,
    ),
  )
  children.push(@types.spacer(0, 1))

  // 帮助
  children.push(
    @types.styled(
      "s: 开始 | p: 暂停 | 空格: 手动输出 | r: 重置 | q: 退出", help_style,
    ),
  )

  let box_props = @types.BoxProps::new()
    .with_title("Streaming Demo")
    .with_width(70)

  @types.box_(box_props, children)
}

///|
fn main {
  @core.run(init_model, update, view)
}
