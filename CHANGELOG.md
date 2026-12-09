# 更新记录

## 0.14.0 · 2026-12-09

首个版本，对齐上游 Open WebUI v0.14.0。

- 打成飞牛 fnOS 原生 fpk，不依赖 Docker，由应用中心直接启停
- 内置 Python 3.12.11 可移植运行时（python-build-standalone），不依赖系统 Python
- 依赖 247 个包，torch 使用 CPU 版；内置 all-MiniLM-L6-v2 向量模型，RAG 离线可用
- 默认端口 5002，`service_port` 与桌面入口一致，端口占用时启动会明确报错
- 数据、日志、密钥统一放在应用数据目录，覆盖升级不丢数据
- 支持 `var/openwebui.env` 覆盖环境变量（关闭离线模式、禁止注册等）