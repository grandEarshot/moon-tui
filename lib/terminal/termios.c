// termios.c - 终端原始模式控制（C 实现）
// 用于 MoonBit FFI 调用

#include <termios.h>
#include <unistd.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <signal.h>
#include <fcntl.h>
#include <moonbit.h>
#include <time.h>
#include <sys/time.h>

// 保存原始终端属性的结构体
// 动态分配，由 MoonBit 管理
typedef struct {
    struct termios original;
    int saved;
} terminal_state_t;

// 获取标准输入的文件描述符
MOONBIT_FFI_EXPORT
int32_t moonbit_tui_stdin_fd(void) {
    return STDIN_FILENO;
}

// 获取标准输出的文件描述符
MOONBIT_FFI_EXPORT
int32_t moonbit_tui_stdout_fd(void) {
    return STDOUT_FILENO;
}

// 创建终端状态结构体
MOONBIT_FFI_EXPORT
void* moonbit_tui_create_state(void) {
    terminal_state_t* state = (terminal_state_t*)malloc(sizeof(terminal_state_t));
    if (state) {
        state->saved = 0;
    }
    return state;
}

// 释放终端状态结构体
MOONBIT_FFI_EXPORT
void moonbit_tui_free_state(void* state) {
    if (state) {
        free(state);
    }
}

// 保存当前终端属性
MOONBIT_FFI_EXPORT
int32_t moonbit_tui_save_state(void* state) {
    if (!state) return -1;
    terminal_state_t* ts = (terminal_state_t*)state;

    if (tcgetattr(STDIN_FILENO, &ts->original) != 0) {
        return -1;
    }
    ts->saved = 1;
    return 0;
}

// 进入原始模式
MOONBIT_FFI_EXPORT
int32_t moonbit_tui_enter_raw_mode(void* state) {
    if (!state) return -1;
    terminal_state_t* ts = (terminal_state_t*)state;

    // 如果还没保存，先保存
    if (!ts->saved) {
        if (tcgetattr(STDIN_FILENO, &ts->original) != 0) {
            return -1;
        }
        ts->saved = 1;
    }

    // 设置原始模式
    struct termios raw = ts->original;

    // 禁用回显和规范模式
    raw.c_lflag &= ~(ECHO | ICANON | ISIG);

    // 禁用特殊字符处理
    raw.c_iflag &= ~(IXON | ICRNL | BRKINT | INPCK | ISTRIP);

    // 保留输出处理，让 \n 自动转换为 \r\n
    // raw.c_oflag &= ~(OPOST);

    // 设置字符大小
    raw.c_cflag |= (CS8);

    // 设置超时：读取阻塞，等待 1 个字符
    raw.c_cc[VMIN] = 1;
    raw.c_cc[VTIME] = 0;

    return tcsetattr(STDIN_FILENO, TCSAFLUSH, &raw);
}

// 恢复终端属性
MOONBIT_FFI_EXPORT
int32_t moonbit_tui_restore_state(void* state) {
    if (!state) return -1;
    terminal_state_t* ts = (terminal_state_t*)state;

    if (!ts->saved) {
        return 0;  // 没有保存过，直接返回成功
    }

    return tcsetattr(STDIN_FILENO, TCSAFLUSH, &ts->original);
}

// 获取终端大小
MOONBIT_FFI_EXPORT
int32_t moonbit_tui_get_width(void) {
    struct winsize ws;
    if (ioctl(STDOUT_FILENO, TIOCGWINSZ, &ws) == -1) {
        return 80;  // 默认宽度
    }
    return ws.ws_col;
}

MOONBIT_FFI_EXPORT
int32_t moonbit_tui_get_height(void) {
    struct winsize ws;
    if (ioctl(STDOUT_FILENO, TIOCGWINSZ, &ws) == -1) {
        return 24;  // 默认高度
    }
    return ws.ws_row;
}

// 检查是否是 TTY
MOONBIT_FFI_EXPORT
int32_t moonbit_tui_is_tty(void) {
    return isatty(STDIN_FILENO) && isatty(STDOUT_FILENO);
}

// 读取单个字节
MOONBIT_FFI_EXPORT
int32_t moonbit_tui_read_byte(void) {
    unsigned char c;
    ssize_t n = read(STDIN_FILENO, &c, 1);
    if (n == 1) {
        return c;
    }
    return -1;  // 读取失败
}

// 检查是否有数据可读（带超时，微秒）
MOONBIT_FFI_EXPORT
int32_t moonbit_tui_has_input(int32_t timeout_us) {
    fd_set readfds;
    struct timeval tv;

    FD_ZERO(&readfds);
    FD_SET(STDIN_FILENO, &readfds);

    tv.tv_sec = timeout_us / 1000000;
    tv.tv_usec = timeout_us % 1000000;

    int result = select(STDIN_FILENO + 1, &readfds, NULL, NULL, &tv);
    return result > 0 ? 1 : 0;
}

// 读取带超时的字节
MOONBIT_FFI_EXPORT
int32_t moonbit_tui_read_byte_timeout(int32_t timeout_us) {
    if (!moonbit_tui_has_input(timeout_us)) {
        return -1;  // 超时
    }
    return moonbit_tui_read_byte();
}

// 写入字符串到 stdout
MOONBIT_FFI_EXPORT
void moonbit_tui_write(moonbit_bytes_t bytes) {
    ssize_t written = write(STDOUT_FILENO, bytes, Moonbit_array_length(bytes));
    if (written >= 0) {
        fsync(STDOUT_FILENO);
    }
}

// 终端大小变化检测
static volatile int resize_detected = 0;

static void sigwinch_handler(int sig) {
    (void)sig;
    resize_detected = 1;
}

// 设置 SIGWINCH 信号处理器
MOONBIT_FFI_EXPORT
void moonbit_tui_setup_resize_handler(void) {
    struct sigaction sa;
    sa.sa_handler = sigwinch_handler;
    sigemptyset(&sa.sa_mask);
    sa.sa_flags = 0;
    sigaction(SIGWINCH, &sa, NULL);
}

// 检查是否发生了 resize 事件
MOONBIT_FFI_EXPORT
int moonbit_tui_check_resize(void) {
    if (resize_detected) {
        resize_detected = 0;
        return 1;
    }
    return 0;
}

// 获取当前时间（毫秒）
MOONBIT_FFI_EXPORT
int64_t moonbit_tui_get_time_ms(void) {
    struct timeval tv;
    gettimeofday(&tv, NULL);
    return (int64_t)tv.tv_sec * 1000 + tv.tv_usec / 1000;
}

// 阻塞读取单个字节（等待直到有数据）
MOONBIT_FFI_EXPORT
int32_t moonbit_tui_read_byte_blocking(void) {
    unsigned char c;
    // 等待数据可读（最多等待 100ms）
    fd_set readfds;
    struct timeval tv;
    FD_ZERO(&readfds);
    FD_SET(STDIN_FILENO, &readfds);
    tv.tv_sec = 0;
    tv.tv_usec = 100000;  // 100ms
    int result = select(STDIN_FILENO + 1, &readfds, NULL, NULL, &tv);
    if (result > 0) {
        ssize_t n = read(STDIN_FILENO, &c, 1);
        if (n == 1) {
            return c;
        }
    }
    return -1;
}
