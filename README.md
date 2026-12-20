# k-digest-fletcher

K0309 · 分组和校验 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

Fletcher-16 与显式大小端的 Fletcher-32、Fletcher-64。使用零初值，最终不足一个字的部分在尾部补零。允许分段更新与非破坏性快照。拒绝含糊或未知的名称。不覆盖协议专用补码和初值变种。

## 架构与安装

公开接口与实现位于 [`digest_fletcher.k`](digest_fletcher.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import digest_fletcher;`：

```sh
k add kense-labs/k-digest-fletcher --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](digest_fletcher.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：五种算法及一个错误名、长度 0–16 与三个切分点，独立按整字加权和生成固定值，核对单次及分段结果和失败保留。另测 abc、abcde、空消息、半字快照后继续更新与无效初始化。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
