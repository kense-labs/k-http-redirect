# k-http-redirect

K0428 · 重定向策略 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

对 301、302、303、307、308 计算下一跳 HTTP(S) 请求计划。相对路径解析、方法改写、正文重放许可、跨来源取消凭据继承、HTTPS 降级拒绝及取消检查。重复原地址和超过跳数上限时停止。不执行网络或自动清理实际请求头，不支持 IDNA 或完整 URL 规范化。

## 使用与验证

在消费项目运行 `k add kense-labs/k-http-redirect` 和 `k lock`，然后在源码中使用 `import http_redirect;`。

[实现](http_redirect.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

六种状态、四种方法、四类目标、是否可重放及是否取消，核对地址、方法、正文、凭据与失败状态。另测相对路径、默认端口、跨来源后返回原站、片段与循环。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
