# k-terminal-diff

K1242 · 最小刷新序列 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

从两个经 resize、replay 构建的帧生成 ANSI 刷新字节，合并同一行连续变更，按双宽字符跳过延续格，恢复目标光标。尺寸变化先清屏。返回连续写入段数，不声称全局最短字节编码。仅支持固定宽度表、单标量、方向键和 SGR 左键按下，不覆盖颜色或真实终端差异。

## 使用与验证

在消费项目运行 `k add kense-labs/k-terminal-diff` 和 `k lock`，然后在源码中使用 `import terminal_diff;`。

[实现](terminal_diff.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

单行四列二元字符所有 16×16 组帧。按异或掩码及相邻位独立判定变更、连续段数与精确输出字节。相同帧无输出。宽字符、截断输入、缩放与鼠标仅在端到端检查。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
