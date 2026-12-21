# 分组和校验接口草案

建议导入名为 `digest_fletcher`。以下为讨论用伪签名，未承诺 K ABI。

```text
init(st: State&, algorithm: const u8[:]) -> i64
reset(st: State&)
update(st: State&, data: const u8[:]) -> i64
finish(st: const State&, out: u64&) -> i64
block_sum(algorithm: const u8[:], data: const u8[:], out: u64&) -> i64
fletcher16(data: const u8[:]) -> u16
fletcher32_le(data: const u8[:]) -> u32
fletcher32_be(data: const u8[:]) -> u32
fletcher64_le(data: const u8[:]) -> u64
fletcher_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 字节序列与算法参数，首个夹具使用「为分组和校验构造最小有效字节序列与算法参数，调用 block_sum。对照组覆盖空输入、abc 和跨块边界输入」 |
| 成功 | 返回指纹或校验结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。未知算法不得自动降级 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
