// demo.mbt - 综合演示（定时器、文本换行、弹窗）

///|
/// 应用状态
struct Model {
  count : Int
  auto_count : Bool
  timer_started : Bool
  long_text : String
  show_modal : Bool
  modal_type : ModalType
}

///|
enum ModalType {
  None
  Info
  Error
  Confirm
}

///|
/// 初始化
fn init_model() -> (Model, @core.Cmd) {
  let long_text = "这是一段很长的文本，用于演示自动换行功能。当文本超过指定的宽度时，会自动换行显示，而不是超出边界。这对于显示用户输入或AI生成的长文本非常有用。MoonBit TUI库提供了完善的文本处理能力，支持中英文混合、ANSI转义序列等特性。"

  (
    {
      count: 0,
      auto_count: false,
      timer_started: false,
      long_text,
      show_modal: false,
      modal_type: ModalType::None,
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
        @types.Key::Char(' ') =>
          // 手动增加计数
          ({ ..model, count: model.count + 1 }, @core.none())
        @types.Key::Char('s') =>
          // 开始/停止自动计数
          if model.auto_count {
            ({ ..model, auto_count: false }, @core.none())
          } else if model.timer_started {
            ({ ..model, auto_count: true }, @core.none())
          } else {
            (
              { ..model, auto_count: true, timer_started: true },
              @core.every(100, @core.Msg::Tick(1)),
            )
          }
        @types.Key::Char('r') =>
          // 重置
          (
            {
              count: 0,
              auto_count: false,
              timer_started: model.timer_started,
              long_text: model.long_text,
              show_modal: false,
              modal_type: ModalType::None,
            },
            @core.none(),
          )
        @types.Key::Char('i') =>
          // 显示信息弹窗
          (
            { ..model, show_modal: true, modal_type: ModalType::Info },
            @core.none(),
          )
        @types.Key::Char('e') =>
          // 显示错误弹窗
          (
            { ..model, show_modal: true, modal_type: ModalType::Error },
            @core.none(),
          )
        @types.Key::Char('c') =>
          // 显示确认弹窗
          (
            { ..model, show_modal: true, modal_type: ModalType::Confirm },
            @core.none(),
          )
        @types.Key::Escape =>
          if model.show_modal {
            // 关闭弹窗
            (
              { ..model, show_modal: false, modal_type: ModalType::None },
              @core.none(),
            )
          } else {
            (model, @core.quit())
          }
        @types.Key::Enter =>
          if model.show_modal {
            match model.modal_type {
              ModalType::Confirm =>
                // 确认后重置
                (
                  {
                    count: 0,
                    auto_count: false,
                    timer_started: model.timer_started,
                    long_text: model.long_text,
                    show_modal: false,
                    modal_type: ModalType::None,
                  },
                  @core.none(),
                )
              _ =>
                // 关闭弹窗
                (
                  { ..model, show_modal: false, modal_type: ModalType::None },
                  @core.none(),
                )
            }
          } else {
            (model, @core.none())
          }
        @types.Key::Ctrl(@types.Key::Char('c')) => (model, @core.quit())
        _ => (model, @core.none())
      }
    @core.Msg::Tick(_) =>
      // 定时器触发 - 周期性定时器会自动续期，不需要返回新命令
      if model.auto_count {
        let new_count = model.count + 1
        ({ ..model, count: new_count }, @core.none())
      } else {
        (model, @core.none())
      }
    @core.Msg::Resize(_, _) => (model, @core.none())
  }
}

///|
/// 视图
fn view(model : Model) -> @types.Element {
  let title_style = @types.Style::new().bold().fg(@types.Color::Cyan)
  let count_style = @types.Style::new().bold().fg(@types.Color::Green)
  let text_style = @types.Style::new().fg(@types.Color::White)
  let help_style = @types.Style::new().fg(@types.Color::BrightBlack)

  let children : Array[@types.Element] = []

  // 标题
  children.push(@types.styled("=== 功能演示 ===", title_style))
  children.push(@types.spacer(0, 1))

  // 定时器演示
  let status = if model.auto_count { "自动计数中..." } else { "已停止" }
  let status_color = if model.auto_count {
    @types.Color::Yellow
  } else {
    @types.Color::BrightBlack
  }
  children.push(
    @types.styled("定时器: \{status}", @types.Style::new().fg(status_color)),
  )
  children.push(@types.styled("计数: \{model.count}", count_style))
  children.push(@types.spacer(0, 1))

  // 文本换行演示
  children.push(
    @types.styled("自动换行演示:", @types.Style::new().bold()),
  )
  let wrapped = @types.wrapped(model.long_text, text_style, 50)
  children.push(wrapped)
  children.push(@types.spacer(0, 1))

  // 帮助信息
  children.push(
    @types.styled(
      "空格: 手动计数 | s: 自动计数 | r: 重置", help_style,
    ),
  )
  children.push(
    @types.styled(
      "i: 信息弹窗 | e: 错误弹窗 | c: 确认弹窗", help_style,
    ),
  )
  children.push(
    @types.styled("Esc: 关闭弹窗/退出 | Ctrl+C: 退出", help_style),
  )

  let box_props = @types.BoxProps::new().with_title("Demo").with_width(60)

  let base = @types.box_(box_props, children)

  // 如果显示弹窗，叠加在内容上
  if model.show_modal {
    let modal_children : Array[@types.Element] = []
    match model.modal_type {
      ModalType::Info =>
        modal_children.push(
          @types.text(
            "这是一个信息弹窗。\n\n用于显示提示信息给用户。",
          ),
        )
      ModalType::Error =>
        modal_children.push(
          @types.styled(
            "操作失败！\n\n发生了一个错误，请检查后重试。",
            @types.Style::new().fg(@types.Color::Red),
          ),
        )
      ModalType::Confirm =>
        modal_children.push(
          @types.text(
            "确定要重置计数器吗？\n\n按 Enter 确认，按 Esc 取消。",
          ),
        )
      ModalType::None => ignore(())
    }

    let modal_props = match model.modal_type {
      ModalType::Info => @types.modal_info("提示", 40)
      ModalType::Error => @types.modal_error("错误", 40)
      ModalType::Confirm => @types.modal_confirm("确认", 40)
      ModalType::None => @types.ModalProps::new()
    }

    let modal_element = @types.modal(modal_props, modal_children)

    // 使用 Column 叠加
    let all_children : Array[@types.Element] = []
    all_children.push(base)
    all_children.push(@types.vspacer(2))
    all_children.push(modal_element)

    @types.column(all_children)
  } else {
    base
  }
}

///|
fn main {
  @core.run(init_model, update, view)
}
