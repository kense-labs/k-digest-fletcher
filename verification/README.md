# 有限域契约验证

- 实现提交 `aa00a9d41b700a26d34a06d9297ab711480515de`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为Fletcher-16 与显式大小端的 Fletcher-32、Fletcher-64。使用零初值，最终不足一个字的部分在尾部补零。允许分段更新与非破坏性快照。拒绝含糊或未知的名称。不覆盖协议专用补码和初值变种。
- [独立判据及枚举](model.k) 生成 306 个观察值，期望为真的有 255 个，为假的有 51 个。
- 输入边界为五种算法及一个错误名、长度 0–16 与三个切分点，独立按整字加权和生成固定值，核对单次及分段结果和失败保留。另测 abc、abcde、空消息、半字快照后继续更新与无效初始化。
- 契约文件 SHA-256 为 `6e65fd63a73f3627bec66a3340ef44d92e87778f8c8ea412f9b8c0791d02df84`。

## 结果

```text
states: 611 generated, 306 distinct, 0 left on queue, depth 2
actions (times enabled): Done=305 Evaluate=305
VERDICT: PASS
states: 613 generated, 307 distinct, 0 left on queue, depth 2
actions (times enabled): Done=306 Evaluate=306
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `copy.used > 0` 改为 `copy.used > 1` 后，第 54 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
