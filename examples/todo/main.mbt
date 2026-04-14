// todo.mbt - TODO 列表示例（BubbleTea 架构 + 样式系统）

///|
/// Todo 项
struct TodoItem {
  text : String
  mut done : Bool
}

///|
/// 应用模式
enum Mode {
  Normal
  Insert
}

///|
/// 应用状态（Model）
struct Model {
  todos : Array[TodoItem]
  mut selected : Int
  mut mode : Mode
  mut input : String
}

///|
/// 初始化
fn init_model() -> (Model, @core.Cmd) {
  let todos : Array[TodoItem] = []
  todos.push({ text: "Learn MoonBit", done: true })
  todos.push({ text: "Build TUI library", done: false })
  todos.push({ text: "Write documentation", done: false })
  todos.push({ text: "添加样式系统", done: true })
  todos.push({ text: "添加布局系统", done: true })
  ({ todos, selected: 0, mode: Mode::Normal, input: "" }, @core.none())
}

///|
/// 更新
fn update(model : Model, msg : @core.Msg) -> (Model, @core.Cmd) {
  match msg {
    @core.Msg::KeyPress(k) =>
      match model.mode {
        Mode::Normal => handle_normal(model, k)
        Mode::Insert => handle_insert(model, k)
      }
    @core.Msg::Resize(_, _) => (model, @core.none())
    @core.Msg::Tick(_) => (model, @core.none())
  }
}

///|
/// 处理普通模式
fn handle_normal(model : Model, key : @types.Key) -> (Model, @core.Cmd) {
  match key {
    @types.Key::Up => {
      if model.selected > 0 {
        model.selected = model.selected - 1
      }
      (model, @core.none())
    }
    @types.Key::Down => {
      if model.selected < model.todos.length() - 1 {
        model.selected = model.selected + 1
      }
      (model, @core.none())
    }
    @types.Key::Enter => {
      if model.todos.length() > 0 && model.selected < model.todos.length() {
        let todo = model.todos[model.selected]
        todo.done = !todo.done
      }
      (model, @core.none())
    }
    @types.Key::Char('i') => {
      model.mode = Mode::Insert
      model.input = ""
      (model, @core.none())
    }
    @types.Key::Char('d') => {
      if model.todos.length() > 0 && model.selected < model.todos.length() {
        ignore(model.todos.remove(model.selected))
        if model.selected >= model.todos.length() && model.selected > 0 {
          model.selected = model.selected - 1
        }
      }
      (model, @core.none())
    }
    @types.Key::Escape => (model, @core.quit())
    @types.Key::Char('q') => (model, @core.quit())
    @types.Key::Ctrl(@types.Key::Char('c')) => (model, @core.quit())
    _ => (model, @core.none())
  }
}

///|
/// 处理插入模式
fn handle_insert(model : Model, key : @types.Key) -> (Model, @core.Cmd) {
  match key {
    @types.Key::Escape => {
      model.mode = Mode::Normal
      (model, @core.none())
    }
    @types.Key::Enter => {
      if model.input.length() > 0 {
        model.todos.push({ text: model.input, done: false })
        model.input = ""
      }
      model.mode = Mode::Normal
      (model, @core.none())
    }
    @types.Key::Backspace => {
      if model.input.length() > 0 {
        let len = model.input.length()
        model.input = model.input[:len - 1].to_string()
      }
      (model, @core.none())
    }
    @types.Key::Char(c) => {
      model.input = model.input + Char::to_string(c)
      (model, @core.none())
    }
    @types.Key::Utf8(s) => {
      model.input = model.input + s
      (model, @core.none())
    }
    _ => (model, @core.none())
  }
}

///|
/// 视图
fn view(model : Model) -> @types.Element {
  // 标题样式
  let title_style = @types.Style::new().bold().fg(@types.Color::Cyan)

  // 已完成项样式
  let done_style = @types.Style::new().dim().fg(@types.Color::Green)

  // 选中项样式
  let selected_style = @types.Style::new().bold().fg(@types.Color::Yellow)

  // 提示样式
  let help_style = @types.Style::new().fg(@types.Color::BrightBlack)

  // 构建子元素
  let children : Array[@types.Element] = []

  // 标题
  children.push(@types.styled("=== TODO List ===", title_style))
  children.push(@types.spacer(0, 1))

  // TODO 列表
  let mut i = 0
  while i < model.todos.length() {
    let todo = model.todos[i]
    let check = if todo.done { "[x] " } else { "[ ] " }
    let prefix = if i == model.selected { "> " } else { "  " }

    // 根据状态选择样式
    let item_style = if i == model.selected {
      selected_style
    } else if todo.done {
      done_style
    } else {
      @types.Style::new()
    }

    children.push(@types.styled("\{prefix}\{check}\{todo.text}", item_style))
    i = i + 1
  }

  children.push(@types.spacer(0, 1))

  // 帮助信息或输入模式
  match model.mode {
    Mode::Insert => {
      let input_style = @types.Style::new().fg(@types.Color::White)
      children.push(@types.styled("New item: \{model.input}_", input_style))
      children.push(@types.spacer(0, 1))
      children.push(@types.styled("Esc: Cancel | Enter: Save", help_style))
    }
    Mode::Normal =>
      children.push(
        @types.styled(
          "i: New | d: Delete | Enter: Toggle | q: Quit", help_style,
        ),
      )
  }

  // 使用 Box 包裹
  let box_props = @types.BoxProps::new()
    .with_title("TUI Demo")
    .with_width(50)
    .with_align(@types.Align::Left)

  @types.box_(box_props, children)
}

///|
fn main {
  @core.run(init_model, update, view)
}
