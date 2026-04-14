// Agent-oriented TUI demo with incremental rendering, async sources and
// improved input/scroll behavior.

///|
const SPINNER_SOURCE_ID : Int = 1

///|
const RESPONSE_SOURCE_ID : Int = 2

///|
enum AgentState {
  Idle
  Thinking
} derive(Eq)

///|
enum Role {
  User
  Assistant
} derive(Eq)

///|
struct Message {
  role : Role
  content : String
  streaming : Bool
}

///|
enum AppMsg {
  AssistantChunk(String)
  AssistantDone
}

///|
struct Model {
  messages : Array[Message]
  input : @types.InputProps
  scroll : @types.ScrollableProps
  state : AgentState
  spinner_frame : Int
  terminal_width : Int
  terminal_height : Int
}

///|
fn init_model() -> (Model, @core.Effect[AppMsg]) {
  let width = 80
  let height = 24
  let input = @types.InputProps::new()
    .with_focused(true)
    .with_placeholder("Ask something, or paste a longer prompt...")
  let scroll = @types.ScrollableProps::new()
    .with_height(message_viewport(height))
    .with_scrollbar(true)
    .with_auto_scroll(true)

  (
    {
      messages: [welcome_message()],
      input,
      scroll,
      state: AgentState::Idle,
      spinner_frame: 0,
      terminal_width: width,
      terminal_height: height,
    },
    @core.no_effect(),
  )
}

///|
fn update(
  model : Model,
  event : @core.Event[AppMsg],
) -> (Model, @core.Effect[AppMsg]) {
  match event {
    @core.Event::KeyPress(key) => handle_key(model, key)
    @core.Event::Paste(text) =>
      if model.state == AgentState::Idle {
        ({ ..model, input: model.input.insert_text(text) }, @core.no_effect())
      } else {
        (model, @core.no_effect())
      }
    @core.Event::Resize(width, height) => {
      let scroll = model.scroll.with_height(message_viewport(height))
      (
        { ..model, terminal_width: width, terminal_height: height, scroll },
        @core.no_effect(),
      )
    }
    @core.Event::Tick(_) =>
      if model.state == AgentState::Thinking {
        ({ ..model, spinner_frame: model.spinner_frame + 1 }, @core.no_effect())
      } else {
        (model, @core.no_effect())
      }
    @core.Event::App(msg) => handle_app_event(model, msg)
  }
}

///|
fn handle_key(model : Model, key : @types.Key) -> (Model, @core.Effect[AppMsg]) {
  if key.is_quit() {
    return (model, @core.quit_effect())
  }

  match key {
    @types.Key::PageUp =>
      ({ ..model, scroll: model.scroll.page_up() }, @core.no_effect())
    @types.Key::PageDown =>
      ({ ..model, scroll: model.scroll.page_down() }, @core.no_effect())
    @types.Key::Ctrl(@types.Key::Char('f')) =>
      (
        { ..model, scroll: model.scroll.resume_follow_tail() },
        @core.no_effect(),
      )
    _ =>
      if model.state == AgentState::Idle {
        handle_idle_key(model, key)
      } else {
        (model, @core.no_effect())
      }
  }
}

///|
fn handle_idle_key(
  model : Model,
  key : @types.Key,
) -> (Model, @core.Effect[AppMsg]) {
  match key {
    @types.Key::Char(c) =>
      (
        { ..model, input: model.input.insert_text(Char::to_string(c)) },
        @core.no_effect(),
      )
    @types.Key::Utf8(text) =>
      ({ ..model, input: model.input.insert_text(text) }, @core.no_effect())
    @types.Key::Backspace =>
      ({ ..model, input: model.input.backspace() }, @core.no_effect())
    @types.Key::Delete =>
      ({ ..model, input: model.input.delete() }, @core.no_effect())
    @types.Key::Left =>
      ({ ..model, input: model.input.move_cursor_left() }, @core.no_effect())
    @types.Key::Right =>
      ({ ..model, input: model.input.move_cursor_right() }, @core.no_effect())
    @types.Key::Home =>
      ({ ..model, input: model.input.move_cursor_home() }, @core.no_effect())
    @types.Key::End =>
      ({ ..model, input: model.input.move_cursor_end() }, @core.no_effect())
    @types.Key::Up =>
      ({ ..model, input: model.input.history_prev() }, @core.no_effect())
    @types.Key::Down =>
      ({ ..model, input: model.input.history_next() }, @core.no_effect())
    @types.Key::Enter => submit_prompt(model)
    _ => (model, @core.no_effect())
  }
}

///|
fn submit_prompt(model : Model) -> (Model, @core.Effect[AppMsg]) {
  let prompt = model.input.value.trim().to_string()
  if prompt.length() == 0 {
    return (model, @core.no_effect())
  }

  let messages = model.messages
  messages.push({ role: Role::User, content: prompt, streaming: false })
  messages.push({ role: Role::Assistant, content: "", streaming: true })

  let next_input = model.input.with_value(prompt).commit()
  let next_model : Model = {
    ..model,
    messages,
    input: next_input,
    scroll: model.scroll.resume_follow_tail(),
    state: AgentState::Thinking,
    spinner_frame: 0,
  }

  let effects = [
    @core.start_source(spinner_source()),
    @core.start_source(response_source(prompt)),
  ]
  (next_model, @core.batch_effects(effects))
}

///|
fn handle_app_event(
  model : Model,
  msg : AppMsg,
) -> (Model, @core.Effect[AppMsg]) {
  match msg {
    AppMsg::AssistantChunk(chunk) => {
      let messages = model.messages
      if messages.length() > 0 {
        let last_idx = messages.length() - 1
        let last = messages[last_idx]
        messages[last_idx] = {
          role: last.role,
          content: last.content + chunk,
          streaming: true,
        }
      }
      ({ ..model, messages, }, @core.no_effect())
    }
    AppMsg::AssistantDone => {
      let messages = model.messages
      if messages.length() > 0 {
        let last_idx = messages.length() - 1
        let last = messages[last_idx]
        messages[last_idx] = {
          role: last.role,
          content: last.content,
          streaming: false,
        }
      }
      (
        { ..model, messages, state: AgentState::Idle },
        @core.cancel(SPINNER_SOURCE_ID),
      )
    }
  }
}

///|
fn spinner_source() -> @core.SourceSpec[AppMsg] {
  @core.source(SPINNER_SOURCE_ID, 80, () => {
    @core.source_emit(@core.tick_event(1))
  })
}

///|
fn response_source(prompt : String) -> @core.SourceSpec[AppMsg] {
  let chunks = split_chunks(mock_response(prompt), 12)
  let mut chunk_index = 0

  @core.source(
    RESPONSE_SOURCE_ID,
    55,
    () => {
      if chunk_index < chunks.length() {
        let chunk = chunks[chunk_index]
        chunk_index = chunk_index + 1
        @core.source_emit(@core.app_event(AppMsg::AssistantChunk(chunk)))
      } else {
        @core.source_done_with(@core.app_event(AppMsg::AssistantDone))
      }
    },
    start_delay_ms=180,
  )
}

///|
fn mock_response(prompt : String) -> String {
  if prompt.contains("render") {
    "The renderer now updates only changed rows instead of clearing the full screen.\nThat matters for agent UIs because long transcripts stop flickering."
  } else if prompt.contains("paste") {
    "Bracketed paste is enabled.\nLarge prompts can be pasted as one logical event, including multi-line content."
  } else if prompt.contains("scroll") {
    "The transcript keeps following the tail until you scroll away.\nUse PageUp/PageDown for manual browsing and Ctrl+F to jump back to the latest output."
  } else if prompt.contains("feature") || prompt.contains("agent") {
    "This TUI is now closer to an agent host UI:\n- incremental rendering\n- background stream sources\n- history-aware input editing\n- tail-follow transcript scrolling"
  } else {
    "Received: " +
    prompt +
    "\n\nThis demo streams a response through a background source instead of blocking the main loop."
  }
}

///|
fn split_chunks(text : String, chunk_size : Int) -> Array[String] {
  let chunks : Array[String] = []
  let size = if chunk_size <= 0 { 1 } else { chunk_size }
  let mut start = 0

  while start < text.length() {
    let end = if start + size > text.length() {
      text.length()
    } else {
      start + size
    }
    chunks.push(text[start:end].to_string())
    start = end
  }

  if chunks.length() == 0 {
    chunks.push("")
  }

  chunks
}

///|
fn welcome_message() -> Message {
  {
    role: Role::Assistant,
    content: "Agent TUI demo ready.\nType, paste, browse history with Up/Down, and scroll the transcript with PageUp/PageDown.",
    streaming: false,
  }
}

///|
fn view(model : Model) -> @types.Element {
  let title_style = @types.Style::new().bold().fg(@types.Color::Cyan)
  let subtitle_style = @types.Style::new().fg(@types.Color::BrightBlack)
  let user_style = @types.Style::new().fg(@types.Color::Green)
  let assistant_style = @types.Style::new().fg(@types.Color::Yellow)
  let help_style = @types.Style::new().fg(@types.Color::BrightBlack)
  let status_style = @types.Style::new().fg(@types.Color::Blue)

  let children : Array[@types.Element] = []
  children.push(@types.styled("MoonBit Agent TUI", title_style))
  children.push(
    @types.styled(
      "Incremental render · async sources · paste-aware input", subtitle_style,
    ),
  )
  children.push(@types.spacer(0, 1))

  let transcript_width = content_width(model.terminal_width)
  let message_elements : Array[@types.Element] = []
  for message in model.messages {
    let (prefix, style) = match message.role {
      Role::User => ("You: ", user_style)
      Role::Assistant => ("AI: ", assistant_style)
    }
    let suffix = if message.streaming { "▌" } else { "" }
    message_elements.push(
      @types.wrapped(prefix + message.content + suffix, style, transcript_width),
    )
  }

  if model.state == AgentState::Thinking {
    let spinner = @types.SpinnerProps::dots()
      .with_frame(model.spinner_frame)
      .with_text(" streaming response")
    message_elements.push(@types.spinner(spinner))
  }

  let scroll = model.scroll.with_height(message_viewport(model.terminal_height))
  children.push(@types.scrollable(scroll, message_elements))
  children.push(@types.spacer(0, 1))

  let status_text = if model.scroll.follow_tail {
    "Transcript: follow tail"
  } else {
    "Transcript: manual scroll"
  }
  children.push(@types.styled(status_text, status_style))
  children.push(@types.spacer(0, 1))

  let input_props = if model.state == AgentState::Idle {
    model.input.with_focused(true)
  } else {
    model.input
    .with_focused(false)
    .with_placeholder("Assistant is streaming...")
  }
  children.push(@types.input(input_props))
  children.push(@types.spacer(0, 1))
  children.push(
    @types.wrapped(
      "Enter: send  Up/Down: history  Left/Right: move cursor  Paste: multi-line prompt  PageUp/PageDown: browse transcript  Ctrl+F: follow latest  Ctrl+C: exit",
      help_style,
      content_width(model.terminal_width),
    ),
  )

  let box_props = @types.BoxProps::new()
    .with_title("Agent")
    .with_width(box_width(model.terminal_width))
    .with_border(true)
    .with_padding(1)

  @types.box_(box_props, children)
}

///|
fn box_width(terminal_width : Int) -> Int {
  let width = if terminal_width > 100 {
    96
  } else if terminal_width > 4 {
    terminal_width - 4
  } else {
    terminal_width
  }
  if width <= 0 {
    1
  } else {
    width
  }
}

///|
fn content_width(terminal_width : Int) -> Int {
  let width = box_width(terminal_width) - 6
  if width <= 8 {
    8
  } else {
    width
  }
}

///|
fn message_viewport(terminal_height : Int) -> Int {
  let viewport = if terminal_height > 14 {
    terminal_height - 11
  } else if terminal_height > 8 {
    terminal_height - 6
  } else {
    3
  }
  if viewport <= 0 {
    1
  } else {
    viewport
  }
}

///|
fn main {
  @core.run_app(init_model, update, view)
}
