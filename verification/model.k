import std;
import digest_fletcher from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let algs = ["Fletcher-16", "Fletcher-32BE", "Fletcher-32LE", "Fletcher-64BE", "Fletcher-64LE", "Fletcher-32"];
    let expected: u64[85] = [0x0, 0x0, 0xc4c4, 0x134e, 0xaf9c, 0x5faf, 0xe788, 0xe26, 0x9688, 0x46af, 0xe29c, 0x314e, 0xf5c4, 0xf500, 0xf500, 0xbbc5, 0xc50, 0x0, 0xff00ff00, 0xffc4ffc4, 0x888a88c5, 0x88d88913, 0x24ec9c13, 0x25c49ceb, 0x5fb039ec, 0x60123a4e, 0xc160614e, 0xc24c623a, 0xd587133b, 0xd5fd13b1, 0x24af4eb1, 0x24af4eb1, 0x386113b2, 0x38eb143c, 0x0, 0xff00ff, 0xc4ffc4ff, 0x8a88c588, 0xd8881389, 0xec24139c, 0xc425eb9c, 0xb05fec39, 0x12604e3a, 0x60c14e61, 0x4cc23a62, 0x87d53b13, 0xfdd5b113, 0xaf24b14e, 0xaf24b14e, 0x6138b213, 0xeb383c14, 0x0, 0xff000000ff000000, 0xffc40000ffc40000, 0xffc48900ffc48900, 0xffc4894effc4894e, 0x1289129e12c4894f, 0x1361129e139c894f, 0x1361af9e139d264f, 0x1361b000139d26b1, 0x4dfed6b13a9d26b1, 0x4eead6b13b8926b1, 0x4eeb87b13b89d7b1, 0x4eeb88273b89d827, 0xc575604e7689d827, 0xc575604e7689d827, 0xc576254e768a9d27, 0xc57625d8768a9db1, 0x0, 0xff000000ff, 0xc4ff0000c4ff, 0x89c4ff0089c4ff, 0x4e89c4ff4e89c4ff, 0x9d138a114e89c512, 0x9d1462114e8a9d12, 0x9db162114f279d12, 0xffb16211b1279d12, 0xb0d8ff4bb1279d39, 0xb0d9eb4bb1288939, 0xb18aeb4bb1d98939, 0x278aeb4c27d9893a, 0x4f6474c127d98975, 0x4f6474c127d98975, 0x502974c1289e8975, 0xda2974c1b29e8975]; var k = 0;
    var data = str(""); for i in 16 { data.push(((i * 197 + 255) % 256) as u8); }
    for alg, i in algs { for n in 17 { for split in [0, n / 2, n] {
        var st = digest_fletcher::State { .. }; var a: u64 = 77; var b: u64 = 88; let rc = digest_fletcher::init(st, alg);
        let other = digest_fletcher::block_sum(alg, data[0..n], a);
        var ok = other == 1 && a == 77 && digest_fletcher::finish(st, b) == 2 && b == 88;
        if rc == 0 && i < 5 {
            digest_fletcher::update(st, data[0..split]); digest_fletcher::update(st, data[split..n]);
            ok = other == 0 && digest_fletcher::finish(st, b) == 0 && a == b && a == expected[i * 17 + n];
        }
        law(k, i < 5, rc == 0, ok); k += 1;
    } } }
}
