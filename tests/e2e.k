import std;
import digest_fletcher from "..";
fn main() {
    var sum: u64 = 7;
    assert(digest_fletcher::block_sum("Fletcher-16", "", sum) == 0 && sum == 0);
    assert(digest_fletcher::block_sum("Fletcher-16", "abc", sum) == 0 && sum == 0x4c27);
    assert(digest_fletcher::block_sum("Fletcher-16", "abcde", sum) == 0 && sum == 0xc8f0);
    assert(digest_fletcher::block_sum("Fletcher-32LE", "abcde", sum) == 0 && sum == 0xf04fc729);
    var st = digest_fletcher::State { .. }; assert(digest_fletcher::init(st, "Fletcher-32LE") == 0 && digest_fletcher::update(st, "abc") == 0);
    assert(digest_fletcher::finish(st, sum) == 0 && st.used == 1);
    assert(digest_fletcher::fletcher_diagnostic(digest_fletcher::init(st, "unknown")) == "unsupported algorithm");
    assert(digest_fletcher::update(st, "de") == 0 && digest_fletcher::finish(st, sum) == 0 && sum == 0xf04fc729);
    print("E2E OK");
}
