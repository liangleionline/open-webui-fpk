# Open WebUI · 飞牛 fnOS 原生应用（FPK）

把 [Open WebUI](https://github.com/open-webui/open-webui) 打包成飞牛 fnOS 的原生 `.fpk` 应用：**不跑 Docker**，跟飞牛自己的应用一样由应用中心启动、停止、升级。

当前打包版本：**0.14.1**（上游 Open WebUI 0.14.0 + 打包修复，上游 0.14.0 为最新 tag）

## 为什么不用 Docker

飞牛上 Docker 容器偶尔会出现网络不通、端口映射失联的问题。这个包直接以应用进程运行，启动链路短一层，网络走宿主机，排障只看一个日志文件。

## 包里装了什么

| 内容 | 说明 |
| --- | --- |
| Open WebUI 0.14.0 | 官方 PyPI 发行版，含已构建好的前端，未改一行上游代码 |
| Python 3.12.11 | 可移植运行时（python-build-standalone），不依赖 NAS 上的 Python |
| 依赖 | 247 个包，torch 用 CPU 版，避免把 CUDA 打进来 |
| all-MiniLM-L6-v2 | RAG 默认向量化模型，已内置，离线也能用 |

安装后占用约 **3GB**（含解压）。

## 安装

1. 应用中心 → 手动安装 → 上传 `openwebui-0.14.1.fpk`
2. 安装完成后启动，首次启动要做数据库初始化，**等 1～3 分钟**（状态从"启动中"变成"运行中"）
3. 打开桌面图标或访问 `http://NAS地址:5002`

> 手机飞牛 App 上传 fpk 有时会报"未知错误"，那是 App 端上传通道的问题，改用 NAS 网页端（:5666）或桌面应用中心上传即可。

## 首次使用

- 第一个注册的账号自动成为管理员。
- 接模型：设置 → 连接，填 OpenAI 兼容地址 + Key（Ollama、vLLM、DeepSeek、通义、月之暗面、各类中转都行）。
- 端口固定 5002，与飞牛其它应用不冲突（navhome 5004、字帖王 5003 等）。

## 数据在哪

```
/var/apps/openwebui/var/data/webui.db     # 账号、对话、设置
/var/apps/openwebui/var/data/uploads/     # 上传文件
/var/apps/openwebui/var/data/vector_db/   # 向量库
/var/apps/openwebui/var/openwebui.log     # 运行日志
/var/apps/openwebui/var/secret_key        # 会话签名密钥
```

升级、重装都不会动这个目录；卸载时也会保留，需要彻底清空请手动删除。

备份直接拷 `webui.db` 和 `uploads/` 就够。

## 自定义环境变量

新建 `/var/apps/openwebui/var/openwebui.env`，一行一个 `KEY=VALUE`，重启应用生效，例如：

```bash
OFFLINE_MODE=False          # 允许联网下载更多模型/插件依赖
ENABLE_SIGNUP=False         # 关掉注册
DEFAULT_MODELS=qwen2.5:7b   # 默认模型
```

## 已修的问题

- **0.14.1**：飞牛调起 `cmd/main` 时环境里没有 `PATH`，pydub 在 import 时读 `os.environ["PATH"]` 直接抛 `KeyError`，应用起不来。现在脚本自己补齐 `PATH`，并加了不依赖外部命令的端口探测兜底。

## 自己构建

需要 Linux x86_64 环境，以及 `uv`、`fnpack`（飞牛官方打包工具）：

```bash
bash scripts/prepare-runtime.sh 0.14.0   # 拉 Python + 依赖 + 向量模型，约 2.8GB
bash scripts/build-fpk.sh                # 产出 dist/openwebui-0.14.1.fpk
```

目录结构：

```
fpk/             # manifest、图标、config、cmd 生命周期脚本、桌面入口
src/runner.py    # 启动入口（等价 open-webui serve，避开 pip 写死的 shebang）
scripts/         # 准备载荷 + 打包
```

只支持 x86 架构（`platform=x86`）。要出 ARM 版，把 `prepare-runtime.sh` 里的 Python 换成 aarch64 的 python-build-standalone，并在 ARM 机器上重装依赖后重新打包。

## 许可

Open WebUI 采用 BSD-3-Clause + 品牌条款（见 `LICENSE.upstream`）。本仓库只做打包，未修改上游代码，包内保留原始版权声明与品牌标识。