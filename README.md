# k-digest-fletcher

K0309 · 分组和校验 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

Fletcher-16 与显式大小端的 Fletcher-32、Fletcher-64。使用零初值，最终不足一个字的部分在尾部补零。允许分段更新与非破坏性快照。拒绝含糊或未知的名称。不覆盖协议专用补码和初值变种。

## 使用与验证

在消费项目运行 `k add kense-labs/k-digest-fletcher` 和 `k lock`，然后在源码中使用 `import digest_fletcher;`。

[实现](digest_fletcher.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

五种算法及一个错误名、长度 0–16 与三个切分点，独立按整字加权和生成固定值，核对单次及分段结果和失败保留。另测 abc、abcde、空消息、半字快照后继续更新与无效初始化。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
