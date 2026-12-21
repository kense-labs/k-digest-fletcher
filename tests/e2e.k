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
    assert(digest_fletcher::block_sum("Fletcher-64LE", "abcdefgh", sum) == 0 && sum != 0);
    assert(digest_fletcher::block_sum("Fletcher-64BE", "abcdefghi", sum) == 0 && sum != 0);
    assert(digest_fletcher::block_sum("Fletcher-32BE", "abcde", sum) == 0 && sum != 0);
    var st2 = digest_fletcher::State { .. }; assert(digest_fletcher::update(st2, "a") == 2 && digest_fletcher::finish(st2, sum) == 2);
    assert(digest_fletcher::fletcher16("abcde") == 0xc8f0);
    assert(digest_fletcher::fletcher32_le("abcde") == 0xf04fc729);
    assert(digest_fletcher::fletcher32_be("abcde") != 0);
    assert(digest_fletcher::fletcher64_le("abcdefgh") != 0);
    digest_fletcher::reset(st);
    assert(digest_fletcher::update(st, "abcde") == 0 && digest_fletcher::finish(st, sum) == 0 && sum == 0xf04fc729);
    print("E2E OK");
}
