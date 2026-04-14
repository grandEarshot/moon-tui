# MoonBit TUI

`grandEarshot/tui` is a terminal UI library for MoonBit inspired by Bubble Tea.
It provides an Elm-style update loop, terminal input handling, ANSI styling,
and a compact widget set for interactive CLIs, dashboards, and agent-like text
interfaces.

## Install

```bash
moon add grandEarshot/tui
```

## Packages

The module is published as focused subpackages:

- `grandEarshot/tui/lib/core`: runtime, commands, effects, timers, and sources
- `grandEarshot/tui/lib/types`: element tree, styles, keys, and widget props
- `grandEarshot/tui/lib/render`: pure rendering helpers
- `grandEarshot/tui/lib/styles`: text width and style helpers
- `grandEarshot/tui/lib/terminal`: raw mode, screen control, ANSI helpers
- `grandEarshot/tui/lib/widget`: low-level widget renderers

Most applications only need `lib/core` and `lib/types`.

## Quick Start

```moonbit nocheck
import "grandEarshot/tui/lib/core" @core
import "grandEarshot/tui/lib/types" @ui

struct Model {
  count : Int
}

fn init() -> (Model, @core.Cmd) {
  ({ count: 0 }, @core.none())
}

fn update(model : Model, msg : @core.Msg) -> (Model, @core.Cmd) {
  match msg {
    @core.Msg::KeyPress(key) =>
      match key {
        @ui.Key::Char('+') => ({ count: model.count + 1 }, @core.none())
        @ui.Key::Char('q')
        | @ui.Key::Escape
        | @ui.Key::Ctrl(@ui.Key::Char('c')) => (model, @core.quit())
        _ => (model, @core.none())
      }
    @core.Msg::Resize(_, _) => (model, @core.none())
    @core.Msg::Tick(_) => (model, @core.none())
  }
}

fn view(model : Model) -> @ui.Element {
  @ui.box_(
    @ui.BoxProps::new().with_title("Counter").with_width(28),
    [
      @ui.text("Count: \{model.count}"),
      @ui.vspacer(1),
      @ui.text("+: increment"),
      @ui.text("q / Esc / Ctrl+C: quit"),
    ],
  )
}

fn main {
  @core.run(init, update, view)
}
```

Interactive terminal applications are currently supported with the native
backend:

```bash
moon run --target native <your-main-package>
```

## Examples

This repository ships runnable examples:

- `moon run --target native examples/demo`
- `moon run --target native examples/todo`
- `moon run --target native examples/widgets`
- `moon run --target native examples/textarea`
- `moon run --target native examples/streaming`
- `moon run --target native examples/resize`
- `moon run --target native examples/agent`

## Local Development

```bash
moon check
moon test
moon info && moon fmt
```

`README.mbt.md` remains the Mooncake-facing README source.
