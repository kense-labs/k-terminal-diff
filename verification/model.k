import std;
import terminal_diff from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for old in 16 { for target in 16 {
        var a = terminal_diff::Frame { .. }; var b = terminal_diff::Frame { .. };
        assert(terminal_diff::resize(a, 4, 1) == 0 && terminal_diff::resize(b, 4, 1) == 0);
        var expected = str(""); var runs = 0;
        let mask = old ^ target;
        for i in 4 {
            let bit = 1 << i;
            assert(terminal_diff::replay(a, if (old & bit) != 0 { "x" } else { "o" }) == 0);
            assert(terminal_diff::replay(b, if (target & bit) != 0 { "x" } else { "o" }) == 0);
            if (mask & bit) != 0 {
                if (mask & (bit >> 1)) == 0 { runs += 1; expected.append(str("\x1b[1;", i + 1, "H")); }
                expected.append(if (target & bit) != 0 { "x" } else { "o" });
            }
        }
        if old != target { expected.append("\x1b[1;4H"); }
        var out = str(""); let rc = terminal_diff::diff_screen(a, b, out);
        law(k, old != target, rc > 0, rc == runs && out[..] == expected[..]); k += 1;
    } }
}
