namespace terminal_diff;
import std;
import .internal.terminal_screen;
struct Frame { screen: terminal_screen::Screen = terminal_screen::Screen { .. }, }
fn diff_diagnostic(rc: i64) -> const u8[:] {
    if rc < 0 { return terminal_screen::screen_diagnostic(-rc); } return "ok";
}
fn resize(frame: Frame&, w: i64, h: i64) -> i64 { return -terminal_screen::resize(frame.screen, w, h); }
fn replay(frame: Frame&, event: const u8[:]) -> i64 { return -terminal_screen::input(frame.screen, event); }
fn move_to(out: u8[>..]&, x: i64, y: i64) { out.append(str("\x1b[", y + 1, ";", x + 1, "H")); }
fn diff_screen(old: const Frame&, next: const Frame&, out: u8[>..]&) -> i64 {
    let w = next.screen.w; let h = next.screen.h;
    if !terminal_screen::inside(next.screen, next.screen.x, next.screen.y) { return -1; }
    let resized = old.screen.w != w || old.screen.h != h;
    if resized { out.append("\x1b[2J"); }
    var runs = 0;
    for y in h {
        var writing = false;
        for x in w {
            let at = y * 120 + x; let cp = next.screen.cells[at];
            if cp < 0 { continue; }
            let was = if resized { 32 } else { old.screen.cells[at] };
            if cp == was { writing = false; continue; }
            if !writing { move_to(out, x, y); runs += 1; writing = true; }
            push_utf8(out, cp);
        }
    }
    if runs > 0 || resized || old.screen.x != next.screen.x || old.screen.y != next.screen.y { move_to(out, next.screen.x, next.screen.y); }
    return runs;
}
