# k-http-redirect

K0428 · 重定向策略 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

对 301、302、303、307、308 计算下一跳 HTTP(S) 请求计划。相对路径解析、方法改写、正文重放许可、跨来源取消凭据继承、HTTPS 降级拒绝及取消检查。重复原地址和超过跳数上限时停止。不执行网络或自动清理实际请求头，不支持 IDNA 或完整 URL 规范化。

## 架构与安装

根门面 [`http_redirect.k`](http_redirect.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import http_redirect;`：

```sh
k add kense-labs/k-http-redirect --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](http_redirect.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：六种状态、四种方法、四类目标、是否可重放及是否取消，核对地址、方法、正文、凭据与失败状态。另测相对路径、默认端口、跨来源后返回原站、片段与循环。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
