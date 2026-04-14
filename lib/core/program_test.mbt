///|
test "core helper constructors preserve command and event structure" {
  assert_true(none() is Cmd::NoneCmd)
  assert_true(quit() is Cmd::Quit)
  assert_true(delay(25, Msg::Tick(9)) is Cmd::Delay(25, Msg::Tick(9)))
  assert_true(
    every(50, Msg::Resize(80, 24)) is Cmd::Every(50, Msg::Resize(80, 24)),
  )

  match batch([quit(), none()]) {
    Cmd::Batch(cmds) => {
      assert_eq(2, cmds.length())
      assert_true(cmds[0] is Cmd::Quit)
      assert_true(cmds[1] is Cmd::NoneCmd)
    }
    _ => assert_true(false)
  }

  let key_evt : Event[String] = key_event(@types.Key::Ctrl(@types.Key::Char('c')))
  let paste_evt : Event[String] = paste_event("paste")
  let resize_evt : Event[String] = resize_event(120, 40)
  let tick_evt : Event[String] = tick_event(7)
  let app_evt : Event[String] = app_event("ready")

  assert_true(key_evt is Event::KeyPress(@types.Key::Ctrl(@types.Key::Char('c'))))
  assert_true(paste_evt is Event::Paste("paste"))
  assert_true(resize_evt is Event::Resize(120, 40))
  assert_true(tick_evt is Event::Tick(7))
  assert_true(app_evt is Event::App("ready"))
}

///|
test "core effect helpers and source helpers keep typed payloads" {
  let idle : Effect[String] = no_effect()
  let quit_now : Effect[String] = quit_effect()
  let sent : Effect[String] = send("hello")
  let delayed : Effect[String] = delay_msg(120, "later")
  let repeated : Effect[String] = every_event(60, tick_event(2))
  let cancelled : Effect[String] = cancel(9)

  assert_true(idle is Effect::NoneEffect)
  assert_true(quit_now is Effect::Quit)
  assert_true(sent is Effect::Emit(Event::App("hello")))
  assert_true(delayed is Effect::Delay(120, Event::App("later")))
  assert_true(repeated is Effect::Every(60, Event::Tick(2)))
  assert_true(cancelled is Effect::Cancel(9))

  let batched : Effect[String] = batch_effects([send("hello"), cancel(9), quit_effect()])
  match batched {
    Effect::Batch(effects) => {
      assert_eq(3, effects.length())
      assert_true(effects[0] is Effect::Emit(Event::App("hello")))
      assert_true(effects[1] is Effect::Cancel(9))
      assert_true(effects[2] is Effect::Quit)
    }
    _ => assert_true(false)
  }

  let spec : SourceSpec[String] = source(
    42,
    80,
    () => source_done_with(app_event("done")),
    start_delay_ms=15,
  )
  assert_eq(42, spec.id)
  assert_eq(80, spec.poll_interval_ms)
  assert_eq(15, spec.start_delay_ms)
  assert_true((spec.poll)() is SourcePoll::DoneWith(Event::App("done")))

  let pending : SourcePoll[String] = source_pending()
  let emitted : SourcePoll[String] = source_emit(app_event("chunk"))
  let done : SourcePoll[String] = source_done()
  assert_true(pending is SourcePoll::Pending)
  assert_true(emitted is SourcePoll::Emit(Event::App("chunk")))
  assert_true(done is SourcePoll::Done)
}
