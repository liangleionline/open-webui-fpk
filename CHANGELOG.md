# 更新记录

## 0.14.1 · 2026-12-09

修复真机安装后启动失败的问题（日志里是 `KeyError: 'PATH'` 导致的 Traceback）。

- `cmd/main` 显式补齐 `PATH`。飞牛调起生命周期脚本时环境变量非常干净，连 `PATH` 都没有，pydub 在 import 阶段读 `os.environ["PATH"]` 就会抛异常
- 端口探测改为三级兜底：`ss` → `curl /health` → bash 内置 `/dev/tcp`，不依赖 NAS 上是否有某个命令
- 用 `env -i` 模拟飞牛的空环境实测通过（起服务、/health 200）

## 0.14.0 · 2026-12-09

首个版本，对齐上游 Open WebUI v0.14.0。

- 打成飞牛 fnOS 原生 fpk，不依赖 Docker，由应用中心直接启停
- 内置 Python 3.12.11 可移植运行时（python-build-standalone），不依赖系统 Python
- 依赖 247 个包，torch 使用 CPU 版；内置 all-MiniLM-L6-v2 向量模型，RAG 离线可用
- 默认端口 5002，`service_port` 与桌面入口一致，端口占用时启动会明确报错
- 数据、日志、密钥统一放在应用数据目录，覆盖升级不丢数据
- 支持 `var/openwebui.env` 覆盖环境变量（关闭离线模式、禁止注册等）