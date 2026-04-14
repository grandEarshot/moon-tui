// widgets_demo.mbt - Widget 演示（进度条、表格、选择器、滚动）

///|
/// 应用状态
struct Model {
  mut progress : Double
  mut table_selected : Int
  mut select_expanded : Bool
  mut select_selected : Int
  mut scroll_offset : Int
}

///|
/// 初始化
fn init_model() -> (Model, @core.Cmd) {
  (
    {
      progress: 0.0,
      table_selected: 0,
      select_expanded: false,
      select_selected: 0,
      scroll_offset: 0,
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
        @types.Key::Char('q') | @types.Key::Escape => (model, @core.quit())
        @types.Key::Char('p') => {
          // 增加进度
          model.progress = model.progress + 0.1
          if model.progress > 1.0 {
            model.progress = 1.0
          }
          (model, @core.none())
        }
        @types.Key::Char('o') => {
          // 减少进度
          model.progress = model.progress - 0.1
          if model.progress < 0.0 {
            model.progress = 0.0
          }
          (model, @core.none())
        }
        @types.Key::Up => {
          if model.table_selected > 0 {
            model.table_selected = model.table_selected - 1
          }
          (model, @core.none())
        }
        @types.Key::Down => {
          if model.table_selected < 9 {
            model.table_selected = model.table_selected + 1
          }
          (model, @core.none())
        }
        @types.Key::Char('s') => {
          // 切换选择器展开状态
          model.select_expanded = !model.select_expanded
          (model, @core.none())
        }
        @types.Key::Char('j') => {
          // 选择器向下
          if model.select_selected < 4 {
            model.select_selected = model.select_selected + 1
          }
          (model, @core.none())
        }
        @types.Key::Char('k') => {
          // 选择器向上
          if model.select_selected > 0 {
            model.select_selected = model.select_selected - 1
          }
          (model, @core.none())
        }
        @types.Key::Char('J') => {
          // 滚动向下
          model.scroll_offset = model.scroll_offset + 1
          (model, @core.none())
        }
        @types.Key::Char('K') => {
          // 滚动向上
          if model.scroll_offset > 0 {
            model.scroll_offset = model.scroll_offset - 1
          }
          (model, @core.none())
        }
        @types.Key::Ctrl(@types.Key::Char('c')) => (model, @core.quit())
        _ => (model, @core.none())
      }
    @core.Msg::Resize(_, _) => (model, @core.none())
    @core.Msg::Tick(_) => (model, @core.none())
  }
}

///|
/// 视图
fn view(model : Model) -> @types.Element {
  let children : Array[@types.Element] = []

  // 标题
  children.push(
    @types.styled(
      "=== Widget Demo ===",
      @types.Style::new().bold().fg(@types.Color::Cyan),
    ),
  )
  children.push(@types.vspacer(1))

  // 进度条
  children.push(@types.styled("Progress Bar:", @types.Style::new().bold()))
  let progress_props = @types.ProgressBarProps::new()
    .with_progress(model.progress)
    .with_width(40)
    .with_color(@types.Color::Green)
  children.push(@types.progress_bar(progress_props))
  children.push(@types.text("  p: +10% | o: -10%"))
  children.push(@types.vspacer(1))

  // 表格
  children.push(
    @types.styled("Table (Up/Down to select):", @types.Style::new().bold()),
  )
  let table_props = @types.TableProps::new()
    .with_columns([5, 15, 10, 8])
    .with_headers(["ID", "Name", "Status", "Score"])
    .with_selected(model.table_selected)
    .with_max_rows(5)

  let rows : Array[@types.TableRow] = []
  rows.push(@types.table_row(["001", "Task Alpha", "Done", "100"]))
  rows.push(@types.table_row(["002", "Task Beta", "Active", "75"]))
  rows.push(@types.table_row(["003", "Task Gamma", "Pending", "0"]))
  rows.push(@types.table_row(["004", "Task Delta", "Done", "95"]))
  rows.push(@types.table_row(["005", "Task Epsilon", "Active", "50"]))
  rows.push(@types.table_row(["006", "Task Zeta", "Pending", "0"]))
  rows.push(@types.table_row(["007", "Task Eta", "Done", "88"]))
  rows.push(@types.table_row(["008", "Task Theta", "Active", "30"]))
  rows.push(@types.table_row(["009", "Task Iota", "Pending", "0"]))
  rows.push(@types.table_row(["010", "Task Kappa", "Done", "100"]))

  children.push(@types.table(table_props, rows))
  children.push(@types.vspacer(1))

  // 选择器
  children.push(
    @types.styled(
      "Select (s: toggle, j/k: navigate):",
      @types.Style::new().bold(),
    ),
  )
  let select_props = @types.SelectProps::new()
    .with_options(["Option A", "Option B", "Option C", "Option D", "Option E"])
    .with_selected(model.select_selected)
    .with_expanded(model.select_expanded)
    .with_max_height(4)
  children.push(@types.select(select_props))
  children.push(@types.vspacer(1))

  // 可滚动列表
  children.push(
    @types.styled("Scrollable (J/K: scroll):", @types.Style::new().bold()),
  )
  let scroll_items : Array[@types.Element] = []
  let mut i = 0
  while i < 20 {
    let item_style = if i % 2 == 0 {
      @types.Style::new()
    } else {
      @types.Style::new().dim()
    }
    scroll_items.push(
      @types.styled("Item \{i + 1}: Some content here", item_style),
    )
    i = i + 1
  }

  let scroll_props = @types.ScrollableProps::new()
    .with_height(5)
    .with_offset(model.scroll_offset)
    .with_scrollbar(true)

  children.push(@types.scrollable(scroll_props, scroll_items))
  children.push(@types.vspacer(1))

  // 帮助
  let help_style = @types.Style::new().fg(@types.Color::BrightBlack)
  children.push(
    @types.styled(
      "p/o: Progress | Up/Down: Table | s/j/k: Select | J/K: Scroll | q: Quit", help_style,
    ),
  )

  @types.column(children)
}

///|
fn main {
  @core.run(init_model, update, view)
}
