namespace digest_fletcher;
import std;
struct State { width: i64 = 0, little: bool = false, modulus: u64 = 0, a: u64 = 0, b: u64 = 0, word: u64 = 0, used: i64 = 0 }
inline fn fletcher_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "unsupported algorithm"; } return "inactive context"; }
fn init(st: State&, algorithm: const u8[:]) -> i64 {
    let width = if algorithm == "Fletcher-16" { 1 } else if algorithm == "Fletcher-32BE" || algorithm == "Fletcher-32LE" { 2 } else if algorithm == "Fletcher-64BE" || algorithm == "Fletcher-64LE" { 4 } else { 0 };
    if width == 0 { return 1; }
    st = State { width: width, little: ends_with(algorithm, "LE"), modulus: ((1 << (8 * width)) - 1) as u64, .. }; return 0;
}
inline fn fold_mod(v: u64, m: u64, bits: i64) -> u64 {
    var x = (v & m) + (v >> bits);
    x = (x & m) + (x >> bits);
    return if x >= m { x - m } else { x };
}
inline fn absorb(st: State&) {
    st.a = (st.a + st.word) % st.modulus; st.b = (st.b + st.a) % st.modulus; st.word = 0; st.used = 0;
}
fn update(st: State&, data: const u8[:]) -> i64 {
    if st.width == 0 { return 2; }
    let w = st.width;
    let n = data.len;
    var pos: i64 = 0;
    if st.used > 0 && n > 0 {
        while pos >= 0 && pos < n && st.used < w {
            let p = if st.little { st.used } else { w - 1 - st.used };
            st.word |= (data[pos] as u64) << (8 * p);
            st.used += 1; pos += 1;
            if st.used == w { absorb(st); }
        }
    }
    var a = st.a; var b = st.b;
    if w == 1 {
        while pos >= 0 && pos < n {
            let end = if pos + 20 < n { pos + 20 } else { n };
            for c in data[pos..end] { a += c as u64; b += a; }
            a = (a & 255) + (a >> 8); b = (b & 255) + (b >> 8);
            pos = end;
        }
        st.a = fold_mod(a, 255, 8); st.b = fold_mod(b, 255, 8);
        return 0;
    }
    if w == 2 {
        while pos >= 0 && pos + 2 <= n {
            let end = if pos + 720 <= n { pos + 720 } else { n - ((n - pos) & 1) };
            while pos >= 0 && pos + 2 <= end && pos + 2 <= n {
                let sl = data[pos..pos + 2];
                let v: u64 = if st.little { (sl[0] as u64) | ((sl[1] as u64) << 8) } else { ((sl[0] as u64) << 8) | (sl[1] as u64) };
                a += v; b += a; pos += 2;
            }
            a = (a & 65535) + (a >> 16); b = (b & 65535) + (b >> 16);
        }
        st.a = fold_mod(a, 65535, 16); st.b = fold_mod(b, 65535, 16);
    } else {
        while pos >= 0 && pos + 4 <= n {
            let end = if pos + 4096 <= n { pos + 4096 } else { n - ((n - pos) & 3) };
            while pos >= 0 && pos + 4 <= end && pos + 4 <= n {
                let sl = data[pos..pos + 4];
                let v: u64 = if st.little {
                    (sl[0] as u64) | ((sl[1] as u64) << 8) | ((sl[2] as u64) << 16) | ((sl[3] as u64) << 24)
                } else {
                    ((sl[0] as u64) << 24) | ((sl[1] as u64) << 16) | ((sl[2] as u64) << 8) | (sl[3] as u64)
                };
                a += v; b += a; pos += 4;
            }
            a = (a & 0xffffffff) + (a >> 32); b = (b & 0xffffffff) + (b >> 32);
        }
        st.a = fold_mod(a, 0xffffffff, 32); st.b = fold_mod(b, 0xffffffff, 32);
    }
    if pos >= 0 && pos < n {
        for c in data[pos..n] {
            let p = if st.little { st.used } else { w - 1 - st.used };
            st.word |= (c as u64) << (8 * p); st.used += 1;
        }
    }
    return 0;
}
inline fn finish(st: const State&, out: u64&) -> i64 {
    if st.width == 0 { return 2; } var copy = st; if copy.used > 0 { absorb(copy); }
    out = (copy.b << (8 * copy.width)) | copy.a; return 0;
}
inline fn block_sum(algorithm: const u8[:], data: const u8[:], out: u64&) -> i64 {
    var st = State { .. }; let rc = init(st, algorithm); if rc != 0 { return rc; } update(st, data); return finish(st, out);
}
inline fn reset(st: State&) { st.a = 0; st.b = 0; st.word = 0; st.used = 0; }
inline fn fletcher16(data: const u8[:]) -> u16 {
    var st = State { width: 1, little: false, modulus: 255, .. };
    update(st, data);
    var out: u64 = 0;
    finish(st, out);
    return out as! u16;
}
inline fn fletcher32_le(data: const u8[:]) -> u32 {
    var st = State { width: 2, little: true, modulus: 65535, .. };
    update(st, data);
    var out: u64 = 0;
    finish(st, out);
    return out as! u32;
}
inline fn fletcher32_be(data: const u8[:]) -> u32 {
    var st = State { width: 2, little: false, modulus: 65535, .. };
    update(st, data);
    var out: u64 = 0;
    finish(st, out);
    return out as! u32;
}
inline fn fletcher64_le(data: const u8[:]) -> u64 {
    var st = State { width: 4, little: true, modulus: 0xffffffff, .. };
    update(st, data);
    var out: u64 = 0;
    finish(st, out);
    return out;
}
