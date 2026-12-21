# 有限域契约验证

- 实现提交 `08b5c3ee70daa31d8b65f28eac06d38b38a4a07f`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为命名跨进程健壮互斥锁，检测持有者异常退出（owner_dead）并支持安全恢复接管，禁止非持有者或重入窃锁。
- [独立判据及枚举](model.k) 生成 12 个观察值，期望为真的有 6 个，为假的有 6 个。
- 输入边界为当前持有者 PID、死亡标记与请求进程 PID 组合共 36 组跨进程加锁校验。
- 契约文件 SHA-256 为 `e0216c39bfb9b2aec9aca6a4d55b3ea289c6c7cd97c934f81e8f08351fb48680`。

## 结果

```text
states: 23 generated, 12 distinct, 0 left on queue, depth 2
actions (times enabled): Done=11 Evaluate=11
VERDICT: PASS
states: 25 generated, 13 distinct, 0 left on queue, depth 2
actions (times enabled): Done=12 Evaluate=12
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if m.owner_pid != 0 && !m.owner_dead {` 改为 `    if m.owner_pid != 0 {` 后，第 10 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
