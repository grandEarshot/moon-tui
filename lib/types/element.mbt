// Element - 表示渲染节点（类似 React 的虚拟 DOM）

///|
/// Element 枚举定义了所有可能的 UI 节点类型
pub enum Element {
  /// 文本节点 - 带样式
  Text(String, Style)
  /// 自动换行文本 - 带样式和最大宽度
  WrappedText(String, Style, Int)
  /// 流式文本 - 用于增量输出（带样式和是否正在流式）
  StreamText(String, Style, Bool)
  /// 边框容器 - 可以包含子元素
  Box(BoxProps, Array[Element])
  /// 列表 - 可选择的项列表
  List(ListProps, Array[Element])
  /// 输入框 - 单行文本输入
  Input(InputProps)
  /// 多行文本输入
  TextArea(TextAreaProps)
  /// 水平布局
  Row(RowProps, Array[Element])
  /// 垂直布局
  Column(ColumnProps, Array[Element])
  /// 空白占位
  Spacer(Int, Int)
  /// 进度条
  ProgressBar(ProgressBarProps)
  /// 表格
  Table(TableProps, Array[TableRow])
  /// 选择器
  Select(SelectProps)
  /// 可滚动容器
  Scrollable(ScrollableProps, Array[Element])
  /// 弹窗（覆盖在内容上）
  Modal(ModalProps, Array[Element])
  /// 加载指示器
  Spinner(SpinnerProps)
}

///|
/// RowProps - 水平布局属性
pub struct RowProps {
  /// 对齐方式
  align : Align
  /// 间距
  gap : Int
}

///|
/// 创建默认 RowProps
pub fn RowProps::new() -> RowProps {
  { align: Align::Left, gap: 0 }
}

///|
/// 设置对齐
pub fn RowProps::with_align(self : RowProps, align : Align) -> RowProps {
  { ..self, align, }
}

///|
/// 设置间距
pub fn RowProps::with_gap(self : RowProps, gap : Int) -> RowProps {
  { ..self, gap, }
}

///|
/// ColumnProps - 垂直布局属性
pub struct ColumnProps {
  /// 对齐方式
  align : Align
  /// 间距
  gap : Int
}

///|
/// 创建默认 ColumnProps
pub fn ColumnProps::new() -> ColumnProps {
  { align: Align::Left, gap: 0 }
}

///|
/// 设置对齐
pub fn ColumnProps::with_align(
  self : ColumnProps,
  align : Align,
) -> ColumnProps {
  { ..self, align, }
}

///|
/// 设置间距
pub fn ColumnProps::with_gap(self : ColumnProps, gap : Int) -> ColumnProps {
  { ..self, gap, }
}

///|
/// 创建文本元素（无样式）
pub fn text(s : String) -> Element {
  Element::Text(s, Style::new())
}

///|
/// 创建带样式的文本
pub fn styled(s : String, style : Style) -> Element {
  Element::Text(s, style)
}

///|
/// 创建流式文本（用于增量输出）
pub fn stream_text(s : String, style : Style, streaming : Bool) -> Element {
  Element::StreamText(s, style, streaming)
}

///|
/// 创建正在流式输出的文本
pub fn streaming(s : String, style : Style) -> Element {
  Element::StreamText(s, style, true)
}

///|
/// 创建已完成流式的文本
pub fn stream_done(s : String, style : Style) -> Element {
  Element::StreamText(s, style, false)
}

///|
/// 创建自动换行文本
pub fn wrapped(s : String, style : Style, max_width : Int) -> Element {
  Element::WrappedText(s, style, max_width)
}

///|
/// 创建边框容器
pub fn box_(props : BoxProps, children : Array[Element]) -> Element {
  Element::Box(props, children)
}

///|
/// 创建简单边框容器（使用默认属性）
pub fn box(children : Array[Element]) -> Element {
  Element::Box(BoxProps::new(), children)
}

///|
/// 创建列表
pub fn list(props : ListProps, items : Array[Element]) -> Element {
  Element::List(props, items)
}

///|
/// 创建输入框
pub fn input(props : InputProps) -> Element {
  Element::Input(props)
}

///|
/// 创建水平布局
pub fn row(children : Array[Element]) -> Element {
  Element::Row(RowProps::new(), children)
}

///|
/// 创建水平布局（带属性）
pub fn row_(props : RowProps, children : Array[Element]) -> Element {
  Element::Row(props, children)
}

///|
/// 创建垂直布局
pub fn column(children : Array[Element]) -> Element {
  Element::Column(ColumnProps::new(), children)
}

///|
/// 创建垂直布局（带属性）
pub fn column_(props : ColumnProps, children : Array[Element]) -> Element {
  Element::Column(props, children)
}

///|
/// 创建空白
pub fn spacer(width : Int, height : Int) -> Element {
  Element::Spacer(width, height)
}

///|
/// 创建水平空白
pub fn hspacer(width : Int) -> Element {
  Element::Spacer(width, 0)
}

///|
/// 创建垂直空白
pub fn vspacer(height : Int) -> Element {
  Element::Spacer(0, height)
}

///|
/// 创建进度条
pub fn progress_bar(props : ProgressBarProps) -> Element {
  Element::ProgressBar(props)
}

///|
/// 创建表格
pub fn table(props : TableProps, rows : Array[TableRow]) -> Element {
  Element::Table(props, rows)
}

///|
/// 创建选择器
pub fn select(props : SelectProps) -> Element {
  Element::Select(props)
}

///|
/// 创建多行文本输入
pub fn textarea(props : TextAreaProps) -> Element {
  Element::TextArea(props)
}

///|
/// 创建可滚动容器
pub fn scrollable(
  props : ScrollableProps,
  children : Array[Element],
) -> Element {
  Element::Scrollable(props, children)
}

///|
/// 创建弹窗
pub fn modal(props : ModalProps, children : Array[Element]) -> Element {
  Element::Modal(props, children)
}

///|
/// 创建加载指示器
pub fn spinner(props : SpinnerProps) -> Element {
  Element::Spinner(props)
}

///|
/// 创建简单加载指示器
pub fn loading(text : String) -> Element {
  Element::Spinner(SpinnerProps::new().with_text(text))
}
