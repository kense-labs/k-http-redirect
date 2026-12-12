# 有限域契约验证

- 实现提交 `f9f8daa769f205e938418b82fe60984185f11ebf`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为对 301、302、303、307、308 计算下一跳 HTTP(S) 请求计划。相对路径解析、方法改写、正文重放许可、跨来源取消凭据继承、HTTPS 降级拒绝及取消检查。重复原地址和超过跳数上限时停止。不执行网络或自动清理实际请求头，不支持 IDNA 或完整 URL 规范化。
- [独立判据及枚举](model.k) 生成 384 个观察值，期望为真的有 68 个，为假的有 316 个。
- 输入边界为六种状态、四种方法、四类目标、是否可重放及是否取消，核对地址、方法、正文、凭据与失败状态。另测相对路径、默认端口、跨来源后返回原站、片段与循环。
- 契约文件 SHA-256 为 `3bea19b308a55d8cfc35989428045dc5af6fb784a50f29c4b6c09d0a6de50e40`。

## 结果

```text
states: 767 generated, 384 distinct, 0 left on queue, depth 2
actions (times enabled): Done=383 Evaluate=383
VERDICT: PASS
states: 769 generated, 385 distinct, 0 left on queue, depth 2
actions (times enabled): Done=384 Evaluate=384
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `before[..] == after[..]` 改为 `before[..] != after[..]` 后，第 0 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
