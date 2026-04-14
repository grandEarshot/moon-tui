// raw.mbt - 终端原始模式控制（MoonBit FFI 绑定）
// 通过 FFI 调用 C 的 termios 函数

///|
/// 终端状态句柄（不透明类型）
#cfg(any(target="native", target="llvm"))
#external
pub type TerminalState

///|
#cfg(any(target="wasm", target="wasm-gc", target="js"))
pub type TerminalState = Unit

///|
/// 创建终端状态
#cfg(any(target="native", target="llvm"))
extern "C" fn moonbit_tui_create_state() -> TerminalState = "moonbit_tui_create_state"

///|
#cfg(any(target="wasm", target="wasm-gc", target="js"))
fn moonbit_tui_create_state() -> TerminalState {
  ()
}

///|
/// 释放终端状态
#cfg(any(target="native", target="llvm"))
extern "C" fn moonbit_tui_free_state(state : TerminalState) -> Unit = "moonbit_tui_free_state"

///|
#cfg(any(target="wasm", target="wasm-gc", target="js"))
fn moonbit_tui_free_state(_state : TerminalState) -> Unit {
  ignore(())
}

///|
/// 保存当前终端状态
#cfg(any(target="native", target="llvm"))
extern "C" fn moonbit_tui_save_state(state : TerminalState) -> Int = "moonbit_tui_save_state"

///|
#cfg(any(target="wasm", target="wasm-gc", target="js"))
fn moonbit_tui_save_state(_state : TerminalState) -> Int {
  0
}

///|
/// 进入原始模式
#cfg(any(target="native", target="llvm"))
extern "C" fn moonbit_tui_enter_raw_mode(state : TerminalState) -> Int = "moonbit_tui_enter_raw_mode"

///|
#cfg(any(target="wasm", target="wasm-gc", target="js"))
fn moonbit_tui_enter_raw_mode(_state : TerminalState) -> Int {
  0
}

///|
/// 恢复终端状态
#cfg(any(target="native", target="llvm"))
extern "C" fn moonbit_tui_restore_state(state : TerminalState) -> Int = "moonbit_tui_restore_state"

///|
#cfg(any(target="wasm", target="wasm-gc", target="js"))
fn moonbit_tui_restore_state(_state : TerminalState) -> Int {
  0
}

///|
/// 获取终端宽度
#cfg(any(target="native", target="llvm"))
extern "C" fn moonbit_tui_get_width() -> Int = "moonbit_tui_get_width"

///|
#cfg(any(target="wasm", target="wasm-gc", target="js"))
fn moonbit_tui_get_width() -> Int {
  80
}

///|
/// 获取终端高度
#cfg(any(target="native", target="llvm"))
extern "C" fn moonbit_tui_get_height() -> Int = "moonbit_tui_get_height"

///|
#cfg(any(target="wasm", target="wasm-gc", target="js"))
fn moonbit_tui_get_height() -> Int {
  24
}

///|
/// 检查是否是 TTY
#cfg(any(target="native", target="llvm"))
extern "C" fn moonbit_tui_is_tty() -> Int = "moonbit_tui_is_tty"

///|
#cfg(any(target="wasm", target="wasm-gc", target="js"))
fn moonbit_tui_is_tty() -> Int {
  0
}

///|
/// 读取单个字节
#cfg(any(target="native", target="llvm"))
extern "C" fn moonbit_tui_read_byte() -> Int = "moonbit_tui_read_byte"

///|
#cfg(any(target="wasm", target="wasm-gc", target="js"))
fn moonbit_tui_read_byte() -> Int {
  -1
}

///|
/// 读取单个字节（阻塞，最多等待100ms）
#cfg(any(target="native", target="llvm"))
extern "C" fn moonbit_tui_read_byte_blocking() -> Int = "moonbit_tui_read_byte_blocking"

///|
#cfg(any(target="wasm", target="wasm-gc", target="js"))
fn moonbit_tui_read_byte_blocking() -> Int {
  -1
}

///|
/// 检查是否有输入（带超时，微秒）
#cfg(any(target="native", target="llvm"))
extern "C" fn moonbit_tui_has_input(timeout_us : Int) -> Int = "moonbit_tui_has_input"

///|
#cfg(any(target="wasm", target="wasm-gc", target="js"))
fn moonbit_tui_has_input(_timeout_us : Int) -> Int {
  0
}

///|
/// 读取单个字节（带超时，微秒）
#cfg(any(target="native", target="llvm"))
extern "C" fn moonbit_tui_read_byte_timeout(timeout_us : Int) -> Int = "moonbit_tui_read_byte_timeout"

///|
#cfg(any(target="wasm", target="wasm-gc", target="js"))
fn moonbit_tui_read_byte_timeout(_timeout_us : Int) -> Int {
  -1
}

///|
/// 设置终端大小变化信号处理器
#cfg(any(target="native", target="llvm"))
extern "C" fn moonbit_tui_setup_resize_handler() -> Unit = "moonbit_tui_setup_resize_handler"

///|
#cfg(any(target="wasm", target="wasm-gc", target="js"))
fn moonbit_tui_setup_resize_handler() -> Unit {
  ignore(())
}

///|
/// 检查是否发生了 resize 事件
#cfg(any(target="native", target="llvm"))
extern "C" fn moonbit_tui_check_resize() -> Int = "moonbit_tui_check_resize"

///|
#cfg(any(target="wasm", target="wasm-gc", target="js"))
fn moonbit_tui_check_resize() -> Int {
  0
}

///|
/// 获取当前时间（毫秒）
#cfg(any(target="native", target="llvm"))
extern "C" fn moonbit_tui_get_time_ms() -> Int64 = "moonbit_tui_get_time_ms"

///|
#cfg(any(target="wasm", target="wasm-gc", target="js"))
fn moonbit_tui_get_time_ms() -> Int64 {
  0
}

///|
/// 终端大小
pub struct Size {
  width : Int
  height : Int
}

///|
/// 终端控制错误
pub enum TerminalError {
  NotTTY
  SaveFailed
  RestoreFailed
  IOError(String)
} derive(Debug)

///|
/// 终端控制器
pub struct Terminal {
  state : TerminalState
  mut in_raw_mode : Bool
}

///|
/// 创建新的终端控制器
pub fn Terminal::new() -> Result[Terminal, TerminalError] {
  // 检查是否是 TTY
  if moonbit_tui_is_tty() == 0 {
    return Err(TerminalError::NotTTY)
  }

  let state = moonbit_tui_create_state()

  // 保存原始状态
  if moonbit_tui_save_state(state) != 0 {
    return Err(TerminalError::SaveFailed)
  }

  Ok({ state, in_raw_mode: false })
}

///|
/// 进入原始模式
pub fn Terminal::enter_raw_mode(self : Terminal) -> Result[Unit, TerminalError] {
  if self.in_raw_mode {
    return Ok(())
  }

  if moonbit_tui_enter_raw_mode(self.state) != 0 {
    return Err(TerminalError::IOError("Failed to enter raw mode"))
  }

  self.in_raw_mode = true
  Ok(())
}

///|
/// 退出原始模式
pub fn Terminal::exit_raw_mode(self : Terminal) -> Result[Unit, TerminalError] {
  if !self.in_raw_mode {
    return Ok(())
  }

  if moonbit_tui_restore_state(self.state) != 0 {
    return Err(TerminalError::RestoreFailed)
  }

  self.in_raw_mode = false
  Ok(())
}

///|
/// 恢复终端状态（无论当前状态如何）
pub fn Terminal::restore(self : Terminal) -> Unit {
  ignore(moonbit_tui_restore_state(self.state))
  self.in_raw_mode = false
}

///|
/// 获取终端大小
pub fn Terminal::get_size(_self : Terminal) -> Size {
  { width: moonbit_tui_get_width(), height: moonbit_tui_get_height() }
}

///|
/// 读取单个字节
pub fn Terminal::read_byte(_self : Terminal) -> Result[Int, TerminalError] {
  let byte = moonbit_tui_read_byte()
  if byte < 0 {
    return Err(TerminalError::IOError("Read failed"))
  }
  Ok(byte)
}

///|
/// 读取单个字节（阻塞，最多等待100ms）
pub fn Terminal::read_byte_blocking(
  _self : Terminal,
) -> Result[Int, TerminalError] {
  let byte = moonbit_tui_read_byte_blocking()
  if byte < 0 {
    Err(TerminalError::IOError("Timeout"))
  } else {
    Ok(byte)
  }
}

///|
/// 检查是否有输入（带超时，毫秒）
pub fn Terminal::has_input(_self : Terminal, timeout_ms : Int) -> Bool {
  moonbit_tui_has_input(timeout_ms * 1000) > 0
}

///|
/// 读取单个字节（带超时，毫秒）
pub fn Terminal::read_byte_timeout(
  _self : Terminal,
  timeout_ms : Int,
) -> Result[Int, TerminalError] {
  let byte = moonbit_tui_read_byte_timeout(timeout_ms * 1000)
  if byte < 0 {
    Err(TerminalError::IOError("Timeout"))
  } else {
    Ok(byte)
  }
}

///|
/// 检查是否在原始模式
pub fn Terminal::is_raw_mode(self : Terminal) -> Bool {
  self.in_raw_mode
}

///|
/// 设置终端大小变化信号处理器
pub fn setup_resize_handler() -> Unit {
  moonbit_tui_setup_resize_handler()
}

///|
/// 检查是否发生了 resize 事件
pub fn check_resize() -> Bool {
  moonbit_tui_check_resize() > 0
}

///|
/// 获取当前终端宽度
pub fn get_width() -> Int {
  moonbit_tui_get_width()
}

///|
/// 获取当前终端高度
pub fn get_height() -> Int {
  moonbit_tui_get_height()
}

///|
/// 获取当前时间（毫秒）
pub fn get_time_ms() -> Int64 {
  moonbit_tui_get_time_ms()
}

///|
/// 析构函数 - 确保恢复终端状态
pub fn Terminal::drop(self : Terminal) -> Unit {
  self.restore()
  moonbit_tui_free_state(self.state)
}
