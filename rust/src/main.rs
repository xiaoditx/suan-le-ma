use std::io::{self, BufRead, Write};

// Windows控制台默认代码页不是UTF-8，中文输出会乱码，手动切一下
#[cfg(windows)]
unsafe extern "system" {
    fn SetConsoleOutputCP(cp: u32) -> i32;
    fn SetConsoleCP(cp: u32) -> i32;
}

fn main() {
    #[cfg(windows)]
    unsafe {
        SetConsoleOutputCP(65001);
        SetConsoleCP(65001);
    }

    let stdin = io::stdin();
    let mut stdout = io::stdout();

    for line in stdin.lock().lines() {
        let input = match line {
            Ok(s) => s,
            Err(_) => break,
        };
        // 去掉行尾 \r\n 和首尾空白
        let input = input.trim();

        let reply = match input {
            "你有没有驾照？" => "有",
            "有就请出示驾照" => "算了嘛警官",
            _ => break,
        };

        writeln!(stdout, "{reply}").unwrap();
    }
}