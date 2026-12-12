import std;
import terminal_diff from "..";
fn main() {
    var a = terminal_diff::Frame { .. }; var b = terminal_diff::Frame { .. };
    assert(terminal_diff::resize(a, 5, 2) == 0 && terminal_diff::resize(b, 5, 2) == 0);
    assert(terminal_diff::replay(b, "\x1b[<0;2;2M") == 0 && terminal_diff::replay(b, "中") == 0);
    assert(terminal_diff::diff_diagnostic(terminal_diff::replay(b, "\x1b[")) == "invalid input event");
    assert(terminal_diff::replay(b, "Z") == 0);
    var bytes = str(""); assert(terminal_diff::diff_screen(a, b, bytes) == 1 && bytes[..] == "\x1b[2;2H中Z\x1b[2;5H");
    a = b;
    assert(terminal_diff::replay(b, "\x1b[<0;3;2M") == 0 && terminal_diff::replay(b, "Q") == 0);
    var clean = str(""); assert(terminal_diff::diff_screen(a, b, clean) == 1 && clean[..] == "\x1b[2;2H Q\x1b[2;4H");
    assert(terminal_diff::resize(b, 1, 1) == 0);
    var narrow = str(""); assert(terminal_diff::diff_screen(a, b, narrow) == 0 && narrow[..] == "\x1b[2J\x1b[1;1H");
    assert(terminal_diff::diff_screen(b, b, narrow) == 0 && narrow[..] == "\x1b[2J\x1b[1;1H");
    print("E2E OK");
}
