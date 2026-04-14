// program.mbt - BubbleTea/Elm 架构核心

///|
/// Msg - 兼容旧 API 的消息类型
pub(all) enum Msg {
  /// 键盘事件
  KeyPress(@types.Key)
  /// 终端大小改变
  Resize(Int, Int)
  /// 定时器事件（带 ID）
  Tick(Int)
}

///|
/// Cmd - 兼容旧 API 的命令类型
pub enum Cmd {
  /// 无命令
  NoneCmd
  /// 退出程序
  Quit
  /// 延迟执行（毫秒，消息）
  Delay(Int, Msg)
  /// 周期性执行（毫秒间隔，消息）
  Every(Int, Msg)
  /// 批量命令
  Batch(Array[Cmd])
}

///|
/// Event - 面向 agent/TUI 应用的泛型事件
pub enum Event[Message] {
  /// 键盘事件
  KeyPress(@types.Key)
  /// bracketed paste
  Paste(String)
  /// 终端大小变化
  Resize(Int, Int)
  /// 定时器事件
  Tick(Int)
  /// 应用自定义事件
  App(Message)
}

///|
/// Effect - 面向 agent/TUI 应用的泛型副作用
pub enum Effect[Message] {
  /// 无副作用
  NoneEffect
  /// 退出程序
  Quit
  /// 立即投递一个事件
  Emit(Event[Message])
  /// 延迟投递事件
  Delay(Int, Event[Message])
  /// 周期性投递事件
  Every(Int, Event[Message])
  /// 启动一个后台 source
  StartSource(SourceSpec[Message])
  /// 取消一个后台 source
  Cancel(Int)
  /// 批量副作用
  Batch(Array[Effect[Message]])
}

///|
/// SourceSpec - 后台 source 定义
pub struct SourceSpec[Message] {
  /// source ID，可用于取消或替换
  id : Int
  /// 轮询间隔（毫秒）
  poll_interval_ms : Int
  /// 首次轮询前的延迟（毫秒）
  start_delay_ms : Int
  /// 轮询函数
  poll : () -> SourcePoll[Message]
}

///|
/// SourcePoll - 单次 source 轮询结果
pub enum SourcePoll[Message] {
  /// 本次没有事件，继续保留 source
  Pending
  /// 产生一个事件，继续保留 source
  Emit(Event[Message])
  /// source 完成
  Done
  /// source 完成并投递最后一个事件
  DoneWith(Event[Message])
}

///|
/// 旧运行时的定时器信息
priv struct Timer {
  id : Int
  expire_time : Int64
  interval : Int
  msg : Msg
}

///|
/// 新运行时的定时器信息
priv struct AppTimer[Message] {
  id : Int
  expire_time : Int64
  interval : Int
  event : Event[Message]
}

///|
/// 运行中的后台 source
priv struct AppSource[Message] {
  id : Int
  poll_interval_ms : Int
  next_poll_at : Int64
  poll : () -> SourcePoll[Message]
}

///|
/// 屏幕缓存，用于增量刷新
priv struct ScreenState {
  width : Int
  lines : Array[String]
}

///|
/// 低层输入事件
priv enum InputEvent {
  Key(@types.Key)
  Paste(String)
}

///|
/// 无操作命令
pub fn none() -> Cmd {
  Cmd::NoneCmd
}

///|
/// 退出命令
pub fn quit() -> Cmd {
  Cmd::Quit
}

///|
/// 延迟执行命令
pub fn delay(ms : Int, msg : Msg) -> Cmd {
  Cmd::Delay(ms, msg)
}

///|
/// 周期性执行命令
pub fn every(ms : Int, msg : Msg) -> Cmd {
  Cmd::Every(ms, msg)
}

///|
/// 批量命令
pub fn batch(cmds : Array[Cmd]) -> Cmd {
  Cmd::Batch(cmds)
}

///|
/// 泛型运行时：无副作用
pub fn[Message] no_effect() -> Effect[Message] {
  Effect::NoneEffect
}

///|
/// 泛型运行时：退出
pub fn[Message] quit_effect() -> Effect[Message] {
  Effect::Quit
}

///|
/// 泛型运行时：立即发送事件
pub fn[Message] emit(event : Event[Message]) -> Effect[Message] {
  Effect::Emit(event)
}

///|
/// 泛型运行时：立即发送应用事件
pub fn[Message] send(msg : Message) -> Effect[Message] {
  Effect::Emit(Event::App(msg))
}

///|
/// 泛型运行时：延迟发送事件
pub fn[Message] delay_event(
  ms : Int,
  event : Event[Message],
) -> Effect[Message] {
  Effect::Delay(ms, event)
}

///|
/// 泛型运行时：延迟发送应用事件
pub fn[Message] delay_msg(ms : Int, msg : Message) -> Effect[Message] {
  Effect::Delay(ms, Event::App(msg))
}

///|
/// 泛型运行时：周期性发送事件
pub fn[Message] every_event(
  ms : Int,
  event : Event[Message],
) -> Effect[Message] {
  Effect::Every(ms, event)
}

///|
/// 泛型运行时：周期性发送应用事件
pub fn[Message] every_msg(ms : Int, msg : Message) -> Effect[Message] {
  Effect::Every(ms, Event::App(msg))
}

///|
/// 泛型运行时：启动后台 source
pub fn[Message] start_source(source : SourceSpec[Message]) -> Effect[Message] {
  Effect::StartSource(source)
}

///|
/// 泛型运行时：取消 source
pub fn[Message] cancel(id : Int) -> Effect[Message] {
  Effect::Cancel(id)
}

///|
/// 泛型运行时：批量副作用
pub fn[Message] batch_effects(
  effects : Array[Effect[Message]],
) -> Effect[Message] {
  Effect::Batch(effects)
}

///|
/// 创建后台 source
pub fn[Message] source(
  id : Int,
  poll_interval_ms : Int,
  poll : () -> SourcePoll[Message],
  start_delay_ms? : Int = 0,
) -> SourceSpec[Message] {
  { id, poll_interval_ms, start_delay_ms, poll }
}

///|
/// 创建键盘事件
pub fn[Message] key_event(key : @types.Key) -> Event[Message] {
  Event::KeyPress(key)
}

///|
/// 创建粘贴事件
pub fn[Message] paste_event(text : String) -> Event[Message] {
  Event::Paste(text)
}

///|
/// 创建 resize 事件
pub fn[Message] resize_event(width : Int, height : Int) -> Event[Message] {
  Event::Resize(width, height)
}

///|
/// 创建 tick 事件
pub fn[Message] tick_event(id : Int) -> Event[Message] {
  Event::Tick(id)
}

///|
/// 创建应用事件
pub fn[Message] app_event(msg : Message) -> Event[Message] {
  Event::App(msg)
}

///|
/// source 轮询：无事件
pub fn[Message] source_pending() -> SourcePoll[Message] {
  SourcePoll::Pending
}

///|
/// source 轮询：继续并发出事件
pub fn[Message] source_emit(event : Event[Message]) -> SourcePoll[Message] {
  SourcePoll::Emit(event)
}

///|
/// source 轮询：完成
pub fn[Message] source_done() -> SourcePoll[Message] {
  SourcePoll::Done
}

///|
/// source 轮询：完成并发出最后事件
pub fn[Message] source_done_with(event : Event[Message]) -> SourcePoll[Message] {
  SourcePoll::DoneWith(event)
}

///|
/// 运行程序 - 兼容旧 BubbleTea 风格 API
pub fn[Model] run(
  init : () -> (Model, Cmd),
  update : (Model, Msg) -> (Model, Cmd),
  view : (Model) -> @types.Element,
) -> Unit {
  let terminal = match open_terminal_session() {
    Some(terminal) => terminal
    None => return
  }

  let (model, init_cmd) = init()
  let mut current_model = model
  let timers : Array[Timer] = []
  let mut next_timer_id = 1
  let mut running = !is_quit(init_cmd)
  let mut screen = empty_screen_state()

  if running {
    next_timer_id = process_cmd(init_cmd, timers, next_timer_id)
    screen = render_view(view(current_model), screen, force_full=true)
  }

  while running {
    let now = @terminal.get_time_ms()

    let mut timer_idx = 0
    while timer_idx < timers.length() && running {
      let timer = timers[timer_idx]
      if now >= timer.expire_time {
        let (new_model, cmd) = update(current_model, timer.msg)
        current_model = new_model

        if timer.interval > 0 {
          timers[timer_idx] = {
            id: timer.id,
            expire_time: now + timer.interval.to_int64(),
            interval: timer.interval,
            msg: timer.msg,
          }
          timer_idx = timer_idx + 1
        } else {
          ignore(timers.remove(timer_idx))
        }

        if is_quit(cmd) {
          running = false
        } else {
          next_timer_id = process_cmd(cmd, timers, next_timer_id)
          screen = render_view(view(current_model), screen)
        }
      } else {
        timer_idx = timer_idx + 1
      }
    }

    if !running {
      break
    }

    if @terminal.check_resize() {
      let width = @terminal.get_width()
      let height = @terminal.get_height()
      let (new_model, cmd) = update(current_model, Msg::Resize(width, height))
      current_model = new_model
      if is_quit(cmd) {
        running = false
      } else {
        next_timer_id = process_cmd(cmd, timers, next_timer_id)
        screen = render_view(view(current_model), screen, force_full=true)
      }
    }

    if !running {
      break
    }

    if @terminal.Terminal::has_input(terminal, 1) {
      match read_event(terminal) {
        Some(msg) => {
          let (new_model, cmd) = update(current_model, msg)
          current_model = new_model
          if is_quit(cmd) {
            running = false
          } else {
            next_timer_id = process_cmd(cmd, timers, next_timer_id)
            screen = render_view(view(current_model), screen)
          }
        }
        None => ignore(())
      }
    }
  }

  close_terminal_session(terminal)
}

///|
/// 运行程序 - 泛型 agent/TUI 运行时
pub fn[Model, Message] run_app(
  init : () -> (Model, Effect[Message]),
  update : (Model, Event[Message]) -> (Model, Effect[Message]),
  view : (Model) -> @types.Element,
) -> Unit {
  let terminal = match open_terminal_session() {
    Some(terminal) => terminal
    None => return
  }

  let (model, init_effect) = init()
  let mut current_model = model
  let timers : Array[AppTimer[Message]] = []
  let sources : Array[AppSource[Message]] = []
  let events : @queue.Queue[Event[Message]] = @queue.new()
  let mut next_timer_id = 1
  let mut running = !is_quit_effect(init_effect)
  let mut screen = empty_screen_state()

  if running {
    next_timer_id = process_effect(
      init_effect, timers, sources, events, next_timer_id,
    )
    screen = render_view(view(current_model), screen, force_full=true)
  }

  while running {
    let now = @terminal.get_time_ms()

    collect_due_timers(timers, events, now)
    poll_sources(sources, events, now)

    if @terminal.check_resize() {
      events.push(Event::Resize(@terminal.get_width(), @terminal.get_height()))
    }

    if @terminal.Terminal::has_input(terminal, 1) {
      match read_input_event(terminal) {
        Some(InputEvent::Key(key)) => events.push(Event::KeyPress(key))
        Some(InputEvent::Paste(text)) => events.push(Event::Paste(text))
        None => ignore(())
      }
    }

    match events.pop() {
      Some(event) => {
        let (new_model, effect) = update(current_model, event)
        current_model = new_model

        if is_quit_effect(effect) {
          running = false
        } else {
          next_timer_id = process_effect(
            effect, timers, sources, events, next_timer_id,
          )
          let force_full = match event {
            Event::Resize(_, _) => true
            _ => false
          }
          screen = render_view(view(current_model), screen, force_full~)
        }
      }
      None => ignore(())
    }
  }

  close_terminal_session(terminal)
}

///|
/// 处理旧命令，返回下一个可用 timer ID
fn process_cmd(cmd : Cmd, timers : Array[Timer], next_id : Int) -> Int {
  match cmd {
    Cmd::NoneCmd | Cmd::Quit => next_id
    Cmd::Delay(ms, msg) => {
      let interval = normalize_interval(ms)
      let now = @terminal.get_time_ms()
      timers.push({
        id: next_id,
        expire_time: now + interval.to_int64(),
        interval: 0,
        msg,
      })
      next_id + 1
    }
    Cmd::Every(ms, msg) => {
      let interval = normalize_interval(ms)
      let now = @terminal.get_time_ms()
      timers.push({
        id: next_id,
        expire_time: now + interval.to_int64(),
        interval,
        msg,
      })
      next_id + 1
    }
    Cmd::Batch(cmds) => {
      let mut id = next_id
      for cmd in cmds {
        id = process_cmd(cmd, timers, id)
      }
      id
    }
  }
}

///|
/// 处理泛型副作用，返回下一个可用 timer ID
fn[Message] process_effect(
  effect : Effect[Message],
  timers : Array[AppTimer[Message]],
  sources : Array[AppSource[Message]],
  events : @queue.Queue[Event[Message]],
  next_id : Int,
) -> Int {
  let now = @terminal.get_time_ms()
  process_effect_at(effect, timers, sources, events, next_id, now)
}

///|
fn[Message] process_effect_at(
  effect : Effect[Message],
  timers : Array[AppTimer[Message]],
  sources : Array[AppSource[Message]],
  events : @queue.Queue[Event[Message]],
  next_id : Int,
  now : Int64,
) -> Int {
  match effect {
    Effect::NoneEffect | Effect::Quit => next_id
    Effect::Emit(event) => {
      events.push(event)
      next_id
    }
    Effect::Delay(ms, event) => {
      let interval = normalize_interval(ms)
      timers.push({
        id: next_id,
        expire_time: now + interval.to_int64(),
        interval: 0,
        event,
      })
      next_id + 1
    }
    Effect::Every(ms, event) => {
      let interval = normalize_interval(ms)
      timers.push({
        id: next_id,
        expire_time: now + interval.to_int64(),
        interval,
        event,
      })
      next_id + 1
    }
    Effect::StartSource(source) => {
      upsert_source(sources, build_source(source, now))
      next_id
    }
    Effect::Cancel(id) => {
      remove_source_by_id(sources, id)
      next_id
    }
    Effect::Batch(effects) => {
      let mut id = next_id
      for effect in effects {
        id = process_effect_at(effect, timers, sources, events, id, now)
      }
      id
    }
  }
}

///|
/// 收集到期的定时器事件
fn[Message] collect_due_timers(
  timers : Array[AppTimer[Message]],
  events : @queue.Queue[Event[Message]],
  now : Int64,
) -> Unit {
  let mut idx = 0
  while idx < timers.length() {
    let timer = timers[idx]
    if now >= timer.expire_time {
      events.push(timer.event)
      if timer.interval > 0 {
        timers[idx] = {
          id: timer.id,
          expire_time: now + timer.interval.to_int64(),
          interval: timer.interval,
          event: timer.event,
        }
        idx = idx + 1
      } else {
        ignore(timers.remove(idx))
      }
    } else {
      idx = idx + 1
    }
  }
}

///|
/// 轮询到期的后台 source
fn[Message] poll_sources(
  sources : Array[AppSource[Message]],
  events : @queue.Queue[Event[Message]],
  now : Int64,
) -> Unit {
  let mut idx = 0
  while idx < sources.length() {
    let source = sources[idx]
    if now < source.next_poll_at {
      idx = idx + 1
      continue
    }

    match (source.poll)() {
      SourcePoll::Pending => {
        sources[idx] = {
          id: source.id,
          poll_interval_ms: source.poll_interval_ms,
          next_poll_at: now + source.poll_interval_ms.to_int64(),
          poll: source.poll,
        }
        idx = idx + 1
      }
      SourcePoll::Emit(event) => {
        events.push(event)
        sources[idx] = {
          id: source.id,
          poll_interval_ms: source.poll_interval_ms,
          next_poll_at: now + source.poll_interval_ms.to_int64(),
          poll: source.poll,
        }
        idx = idx + 1
      }
      SourcePoll::Done => ignore(sources.remove(idx))
      SourcePoll::DoneWith(event) => {
        events.push(event)
        ignore(sources.remove(idx))
      }
    }
  }
}

///|
fn[Message] build_source(
  source : SourceSpec[Message],
  now : Int64,
) -> AppSource[Message] {
  let delay = normalize_delay(source.start_delay_ms)
  {
    id: source.id,
    poll_interval_ms: normalize_interval(source.poll_interval_ms),
    next_poll_at: now + delay.to_int64(),
    poll: source.poll,
  }
}

///|
fn[Message] upsert_source(
  sources : Array[AppSource[Message]],
  source : AppSource[Message],
) -> Unit {
  let mut idx = 0
  while idx < sources.length() {
    if sources[idx].id == source.id {
      sources[idx] = source
      return
    }
    idx = idx + 1
  }
  sources.push(source)
}

///|
fn[Message] remove_source_by_id(
  sources : Array[AppSource[Message]],
  id : Int,
) -> Unit {
  let mut idx = 0
  while idx < sources.length() {
    if sources[idx].id == id {
      ignore(sources.remove(idx))
    } else {
      idx = idx + 1
    }
  }
}

///|
/// 检查是否是退出命令
fn is_quit(cmd : Cmd) -> Bool {
  match cmd {
    Cmd::Quit => true
    _ => false
  }
}

///|
/// 检查是否是退出副作用
fn[Message] is_quit_effect(effect : Effect[Message]) -> Bool {
  match effect {
    Effect::Quit => true
    _ => false
  }
}

///|
/// 创建空屏幕缓存
fn empty_screen_state() -> ScreenState {
  { width: 0, lines: [] }
}

///|
/// 渲染视图，默认增量刷新
fn render_view(
  element : @types.Element,
  previous : ScreenState,
  force_full? : Bool = false,
) -> ScreenState {
  let width = terminal_width()
  let next_lines = render_lines(element, width)

  if force_full || previous.width != width || previous.lines.length() == 0 {
    let content = next_lines.iter().join("\n")
    @terminal.write("\{@terminal.clear_screen_and_home()}\{content}")
    return { width, lines: next_lines }
  }

  let patches : Array[String] = []
  let min_len = if previous.lines.length() < next_lines.length() {
    previous.lines.length()
  } else {
    next_lines.length()
  }

  let mut row = 0
  while row < min_len {
    if previous.lines[row] != next_lines[row] {
      patches.push(
        "\{@terminal.cursor_position(row + 1, 1)}\{@terminal.clear_line()}\{next_lines[row]}",
      )
    }
    row = row + 1
  }

  let mut extra_row = min_len
  while extra_row < next_lines.length() {
    patches.push(
      "\{@terminal.cursor_position(extra_row + 1, 1)}\{@terminal.clear_line()}\{next_lines[extra_row]}",
    )
    extra_row = extra_row + 1
  }

  let mut clear_row = next_lines.length()
  while clear_row < previous.lines.length() {
    patches.push(
      "\{@terminal.cursor_position(clear_row + 1, 1)}\{@terminal.clear_line()}",
    )
    clear_row = clear_row + 1
  }

  if patches.length() > 0 {
    @terminal.write(patches.iter().join(""))
  }

  { width, lines: next_lines }
}

///|
fn render_lines(element : @types.Element, width : Int) -> Array[String] {
  let rendered = @render.render_with_width(element, width)
  lines_from_rendered(rendered)
}

///|
fn lines_from_rendered(rendered : String) -> Array[String] {
  let raw_lines = rendered.split("\n").to_array()
  let lines : Array[String] = []
  for line in raw_lines {
    lines.push(line.to_string())
  }

  if lines.length() > 1 && lines[lines.length() - 1].length() == 0 {
    ignore(lines.remove(lines.length() - 1))
  }

  if lines.length() == 0 {
    lines.push("")
  }

  lines
}

///|
fn terminal_width() -> Int {
  let width = @terminal.get_width()
  if width <= 0 {
    1
  } else {
    width
  }
}

///|
/// 初始化终端会话
fn open_terminal_session() -> @terminal.Terminal? {
  let terminal = match @terminal.Terminal::new() {
    Ok(terminal) => terminal
    Err(_) => {
      println("Error: Not a TTY")
      return None
    }
  }

  @terminal.write(@terminal.disable_mouse())
  @terminal.write(@terminal.disable_decckm())

  match @terminal.Terminal::enter_raw_mode(terminal) {
    Ok(_) => ignore(())
    Err(_) => {
      println("Error entering raw mode")
      return None
    }
  }

  @terminal.write(@terminal.enter_alt_screen())
  @terminal.write(@terminal.disable_decckm())
  @terminal.write(@terminal.enable_bracketed_paste())
  @terminal.write(@terminal.cursor_hide())
  @terminal.setup_resize_handler()
  Some(terminal)
}

///|
/// 关闭终端会话
fn close_terminal_session(terminal : @terminal.Terminal) -> Unit {
  @terminal.write(
    "\{@terminal.reset()}\{@terminal.disable_bracketed_paste()}\{@terminal.exit_alt_screen()}\{@terminal.cursor_show()}\{@terminal.disable_mouse()}",
  )
  @terminal.Terminal::restore(terminal)
}

///|
/// 读取事件（兼容旧 API）
pub fn read_event(terminal : @terminal.Terminal) -> Msg? {
  match read_input_event(terminal) {
    Some(InputEvent::Key(key)) => Some(Msg::KeyPress(key))
    Some(InputEvent::Paste(text)) => Some(Msg::KeyPress(@types.Key::Utf8(text)))
    None => None
  }
}

///|
/// 读取按键（兼容旧 API）
pub fn read_key(terminal : @terminal.Terminal) -> @types.Key? {
  let event = read_event(terminal)
  match event {
    Some(Msg::KeyPress(key)) => Some(key)
    _ => None
  }
}

///|
/// 读取输入事件（键盘/粘贴）
fn read_input_event(terminal : @terminal.Terminal) -> InputEvent? {
  let byte = match @terminal.Terminal::read_byte(terminal) {
    Ok(byte) => byte
    Err(_) => return None
  }

  if byte == 3 {
    return Some(InputEvent::Key(@types.Key::Ctrl(@types.Key::Char('c'))))
  }

  if byte == 27 {
    if @terminal.Terminal::has_input(terminal, 1) {
      let seq = read_escape_sequence(terminal)
      if is_bracketed_paste_start(seq) {
        return Some(InputEvent::Paste(read_bracketed_paste(terminal)))
      }
      if seq.length() > 0 {
        match parse_escape_sequence(seq) {
          Some(key) => return Some(InputEvent::Key(key))
          None => return None
        }
      }
    }
    return Some(InputEvent::Key(@types.Key::Escape))
  }

  if byte == 13 {
    return Some(InputEvent::Key(@types.Key::Enter))
  }

  if byte == 9 {
    return Some(InputEvent::Key(@types.Key::Tab))
  }

  if byte == 127 || byte == 8 {
    return Some(InputEvent::Key(@types.Key::Backspace))
  }

  if byte >= 1 && byte <= 26 && byte != 3 && byte != 9 && byte != 13 {
    let c = Int::unsafe_to_char(byte + 96)
    return Some(InputEvent::Key(@types.Key::Ctrl(@types.Key::Char(c))))
  }

  if byte >= 192 {
    match read_utf8_char(terminal, byte) {
      Some(text) => return Some(InputEvent::Key(@types.Key::Utf8(text)))
      None => return None
    }
  }

  match parse_single_key(byte) {
    Some(key) => Some(InputEvent::Key(key))
    None => None
  }
}

///|
/// 读取转义序列
fn read_escape_sequence(terminal : @terminal.Terminal) -> Array[Int] {
  let seq : Array[Int] = []

  match @terminal.Terminal::read_byte_blocking(terminal) {
    Ok(byte) => {
      seq.push(byte)

      if byte == 91 || byte == 79 {
        let mut count = 1
        while count < 8 && !is_escape_sequence_complete(seq) {
          if !@terminal.Terminal::has_input(terminal, 1) {
            break
          }
          match @terminal.Terminal::read_byte_blocking(terminal) {
            Ok(next) => {
              seq.push(next)
              count = count + 1
            }
            Err(_) => break
          }
        }
      }
    }
    Err(_) => ignore(())
  }

  seq
}

///|
fn is_escape_sequence_complete(seq : Array[Int]) -> Bool {
  if seq.length() == 0 {
    return false
  }

  if seq[0] == 79 {
    return seq.length() >= 2
  }

  if seq[0] == 91 {
    let last = seq[seq.length() - 1]
    return last >= 64 && last <= 126
  }

  true
}

///|
fn is_bracketed_paste_start(seq : Array[Int]) -> Bool {
  seq.length() == 5 &&
  seq[0] == 91 &&
  seq[1] == 50 &&
  seq[2] == 48 &&
  seq[3] == 48 &&
  seq[4] == 126
}

///|
/// 解析键盘转义序列
fn parse_escape_sequence(seq : Array[Int]) -> @types.Key? {
  if seq.length() == 0 {
    return Some(@types.Key::Escape)
  }

  if seq[0] == 91 {
    if seq.length() == 2 {
      let c = seq[1]
      if c == 65 {
        return Some(@types.Key::Up)
      }
      if c == 66 {
        return Some(@types.Key::Down)
      }
      if c == 67 {
        return Some(@types.Key::Right)
      }
      if c == 68 {
        return Some(@types.Key::Left)
      }
      if c == 72 {
        return Some(@types.Key::Home)
      }
      if c == 70 {
        return Some(@types.Key::End)
      }
      return Some(@types.Key::Unknown("[\{Int::unsafe_to_char(c)}"))
    }

    if seq[seq.length() - 1] == 126 {
      let num = parse_sequence_number(seq, 1)
      let has_modifier = seq.length() >= 5 && seq[2] == 59
      let modifier = if has_modifier { seq[3] - 48 } else { 0 }

      let key = match num {
        1 => Some(@types.Key::Home)
        3 => Some(@types.Key::Delete)
        4 => Some(@types.Key::End)
        5 => Some(@types.Key::PageUp)
        6 => Some(@types.Key::PageDown)
        11 => Some(@types.Key::F(1))
        12 => Some(@types.Key::F(2))
        13 => Some(@types.Key::F(3))
        14 => Some(@types.Key::F(4))
        15 => Some(@types.Key::F(5))
        17 => Some(@types.Key::F(6))
        18 => Some(@types.Key::F(7))
        19 => Some(@types.Key::F(8))
        20 => Some(@types.Key::F(9))
        21 => Some(@types.Key::F(10))
        23 => Some(@types.Key::F(11))
        24 => Some(@types.Key::F(12))
        _ => None
      }

      return apply_modifier(key, modifier, seq)
    }

    if seq.length() >= 5 && seq[1] == 49 && seq[2] == 59 {
      let modifier = seq[3]
      let direction = seq[4]
      let key = match direction {
        65 => Some(@types.Key::Up)
        66 => Some(@types.Key::Down)
        67 => Some(@types.Key::Right)
        68 => Some(@types.Key::Left)
        _ => None
      }
      return apply_modifier(key, modifier - 48, seq)
    }

    return Some(@types.Key::Unknown(seq_to_string(seq)))
  }

  if seq[0] == 79 {
    if seq.length() == 2 {
      let c = seq[1]
      if c == 80 {
        return Some(@types.Key::F(1))
      }
      if c == 81 {
        return Some(@types.Key::F(2))
      }
      if c == 82 {
        return Some(@types.Key::F(3))
      }
      if c == 83 {
        return Some(@types.Key::F(4))
      }
      if c == 65 {
        return Some(@types.Key::Up)
      }
      if c == 66 {
        return Some(@types.Key::Down)
      }
      if c == 67 {
        return Some(@types.Key::Right)
      }
      if c == 68 {
        return Some(@types.Key::Left)
      }
    }
    return Some(@types.Key::Unknown(seq_to_string(seq)))
  }

  Some(@types.Key::Unknown(seq_to_string(seq)))
}

///|
fn apply_modifier(
  key : @types.Key?,
  modifier : Int,
  seq : Array[Int],
) -> @types.Key? {
  match key {
    Some(key) =>
      if modifier == 2 {
        Some(@types.Key::Shift(key))
      } else if modifier == 3 {
        Some(@types.Key::Alt(key))
      } else if modifier == 5 {
        Some(@types.Key::Ctrl(key))
      } else {
        Some(key)
      }
    None => Some(@types.Key::Unknown(seq_to_string(seq)))
  }
}

///|
/// 序列转字符串（用于调试）
fn seq_to_string(seq : Array[Int]) -> String {
  let mut s = ""
  for b in seq {
    if b >= 32 && b < 127 {
      s = s + Char::to_string(Int::unsafe_to_char(b))
    } else {
      s = s + "\\x\{b}"
    }
  }
  s
}

///|
/// 解析序列中的数字
fn parse_sequence_number(seq : Array[Int], start : Int) -> Int {
  let mut num = 0
  let mut i = start
  while i < seq.length() {
    let c = seq[i]
    if c >= 48 && c <= 57 {
      num = num * 10 + (c - 48)
    } else {
      break
    }
    i = i + 1
  }
  num
}

///|
/// 解析单字节按键
fn parse_single_key(byte : Int) -> @types.Key? {
  if byte < 0 {
    return None
  }

  if byte == 13 {
    return Some(@types.Key::Enter)
  }
  if byte == 9 {
    return Some(@types.Key::Tab)
  }
  if byte == 127 || byte == 8 {
    return Some(@types.Key::Backspace)
  }
  if byte >= 32 && byte < 127 {
    return Some(@types.Key::Char(Int::unsafe_to_char(byte)))
  }
  None
}

///|
/// 读取 UTF-8 字符
fn read_utf8_char(terminal : @terminal.Terminal, first_byte : Int) -> String? {
  let num_bytes = if first_byte >= 240 {
    4
  } else if first_byte >= 224 {
    3
  } else if first_byte >= 192 {
    2
  } else {
    return None
  }

  let bytes : Array[Int] = [first_byte]
  let mut i = 1
  while i < num_bytes {
    match @terminal.Terminal::read_byte_timeout(terminal, 50) {
      Ok(byte) =>
        if byte >= 128 && byte < 192 {
          bytes.push(byte)
        } else {
          return None
        }
      Err(_) => return None
    }
    i = i + 1
  }

  match decode_utf8(bytes) {
    Some(codepoint) => Some(Char::to_string(Int::unsafe_to_char(codepoint)))
    None => None
  }
}

///|
/// 解码 UTF-8
fn decode_utf8(bytes : Array[Int]) -> Int? {
  let len = bytes.length()
  if len == 0 {
    return None
  }

  let first = bytes[0]

  if len == 2 {
    return Some(((first & 0x1F) << 6) | (bytes[1] & 0x3F))
  }

  if len == 3 {
    return Some(
      ((first & 0x0F) << 12) | ((bytes[1] & 0x3F) << 6) | (bytes[2] & 0x3F),
    )
  }

  if len == 4 {
    return Some(
      ((first & 0x07) << 18) |
      ((bytes[1] & 0x3F) << 12) |
      ((bytes[2] & 0x3F) << 6) |
      (bytes[3] & 0x3F),
    )
  }

  None
}

///|
/// 读取 bracketed paste 内容
fn read_bracketed_paste(terminal : @terminal.Terminal) -> String {
  let closing : Array[Int] = [27, 91, 50, 48, 49, 126]
  let buffered : Array[Int] = []
  let payload : Array[Int] = []

  while true {
    match @terminal.Terminal::read_byte_blocking(terminal) {
      Ok(byte) => {
        buffered.push(byte)

        while buffered.length() > 0 && !is_prefix(buffered, closing) {
          payload.push(buffered[0])
          ignore(buffered.remove(0))
        }

        if buffered.length() == closing.length() {
          return decode_bytes_lossy(payload)
        }
      }
      Err(_) => {
        for byte in buffered {
          payload.push(byte)
        }
        return decode_bytes_lossy(payload)
      }
    }
  }

  ""
}

///|
fn is_prefix(candidate : Array[Int], target : Array[Int]) -> Bool {
  if candidate.length() > target.length() {
    return false
  }

  let mut idx = 0
  while idx < candidate.length() {
    if candidate[idx] != target[idx] {
      return false
    }
    idx = idx + 1
  }

  true
}

///|
fn decode_bytes_lossy(bytes : Array[Int]) -> String {
  let raw : Array[Byte] = []
  for byte in bytes {
    raw.push(byte.to_byte())
  }
  @utf8.decode_lossy(Bytes::from_array(raw))
}

///|
fn normalize_interval(ms : Int) -> Int {
  if ms <= 0 {
    1
  } else {
    ms
  }
}

///|
fn normalize_delay(ms : Int) -> Int {
  if ms < 0 {
    0
  } else {
    ms
  }
}
