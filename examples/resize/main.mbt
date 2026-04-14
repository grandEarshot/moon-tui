// resize.mbt - 测试终端大小变化检测

///|
/// 应用状态
struct Model {
  width : Int
  height : Int
  resize_count : Int
}

///|
/// 初始化
fn init_model() -> (Model, @core.Cmd) {
  let width = @terminal.get_width()
  let height = @terminal.get_height()
  ({ width, height, resize_count: 0 }, @core.none())
}

///|
/// 更新
fn update(model : Model, msg : @core.Msg) -> (Model, @core.Cmd) {
  match msg {
    @core.Msg::Resize(width, height) =>
      ({ width, height, resize_count: model.resize_count + 1 }, @core.none())
    @core.Msg::KeyPress(k) =>
      match k {
        @types.Key::Char('q') | @types.Key::Escape => (model, @core.quit())
        @types.Key::Ctrl(@types.Key::Char('c')) => (model, @core.quit())
        _ => (model, @core.none())
      }
    @core.Msg::Tick(_) => (model, @core.none())
  }
}

///|
/// 视图
fn view(model : Model) -> @types.Element {
  let title_style = @types.Style::new().bold().fg(@types.Color::Cyan)
  let info_style = @types.Style::new().fg(@types.Color::Green)
  let help_style = @types.Style::new().fg(@types.Color::BrightBlack)

  let children : Array[@types.Element] = []

  children.push(@types.styled("=== 终端大小检测 ===", title_style))
  children.push(@types.spacer(0, 1))

  children.push(@types.styled("宽度: \{model.width} 列", info_style))
  children.push(@types.styled("高度: \{model.height} 行", info_style))
  children.push(@types.spacer(0, 1))

  children.push(
    @types.styled(
      "Resize 事件次数: \{model.resize_count}",
      @types.Style::new().fg(@types.Color::Yellow),
    ),
  )
  children.push(@types.spacer(0, 1))

  children.push(
    @types.styled("调整终端窗口大小来测试...", help_style),
  )
  children.push(@types.styled("按 q 或 Esc 退出", help_style))

  let box_props = @types.BoxProps::new()
    .with_title("Resize Demo")
    .with_width(50)

  @types.box_(box_props, children)
}

///|
fn main {
  @core.run(init_model, update, view)
}
