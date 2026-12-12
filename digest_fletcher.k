namespace digest_fletcher;
import std;
struct State { width: i64 = 0, little: bool = false, modulus: u64 = 0, a: u64 = 0, b: u64 = 0, word: u64 = 0, used: i64 = 0 }
fn fletcher_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "unsupported algorithm"; } return "inactive context"; }
fn init(st: State&, algorithm: const u8[:]) -> i64 {
    let width = if algorithm == "Fletcher-16" { 1 } else if algorithm == "Fletcher-32BE" || algorithm == "Fletcher-32LE" { 2 } else if algorithm == "Fletcher-64BE" || algorithm == "Fletcher-64LE" { 4 } else { 0 };
    if width == 0 { return 1; }
    st = State { width: width, little: ends_with(algorithm, "LE"), modulus: ((1 << (8 * width)) - 1) as u64, .. }; return 0;
}
fn absorb(st: State&) {
    st.a = (st.a + st.word) % st.modulus; st.b = (st.b + st.a) % st.modulus; st.word = 0; st.used = 0;
}
fn update(st: State&, data: const u8[:]) -> i64 {
    if st.width == 0 { return 2; }
    for c in data {
        let pos = if st.little { st.used } else { st.width - 1 - st.used };
        st.word |= (c as u64) << (8 * pos); st.used += 1; if st.used == st.width { absorb(st); }
    }
    return 0;
}
// Only pad the final partial word. A snapshot leaves further updates possible.
fn finish(st: const State&, out: u64&) -> i64 {
    if st.width == 0 { return 2; } var copy = st; if copy.used > 0 { absorb(copy); }
    out = (copy.b << (8 * copy.width)) | copy.a; return 0;
}
fn block_sum(algorithm: const u8[:], data: const u8[:], out: u64&) -> i64 {
    var st = State { .. }; let rc = init(st, algorithm); if rc != 0 { return rc; } update(st, data); return finish(st, out);
}
