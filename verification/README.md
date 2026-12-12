# 有限域契约验证

- 实现提交 `fae1915fe65e655b09d1f2db794de04729a701d1`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为从两个经 resize、replay 构建的帧生成 ANSI 刷新字节，合并同一行连续变更，按双宽字符跳过延续格，恢复目标光标。尺寸变化先清屏。返回连续写入段数，不声称全局最短字节编码。仅支持固定宽度表、单标量、方向键和 SGR 左键按下，不覆盖颜色或真实终端差异。
- [独立判据及枚举](model.k) 生成 256 个观察值，期望为真的有 240 个，为假的有 16 个。
- 输入边界为单行四列二元字符所有 16×16 组帧。按异或掩码及相邻位独立判定变更、连续段数与精确输出字节。相同帧无输出。宽字符、截断输入、缩放与鼠标仅在端到端检查。
- 契约文件 SHA-256 为 `abcd262b28abb07469195a0765c2a10543f9f5973ba37cb6fd5e5e04bb6cac6e`。

## 结果

```text
states: 511 generated, 256 distinct, 0 left on queue, depth 2
actions (times enabled): Done=255 Evaluate=255
VERDICT: PASS
states: 513 generated, 257 distinct, 0 left on queue, depth 2
actions (times enabled): Done=256 Evaluate=256
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `cp == was` 改为 `cp != was` 后，第 0 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
