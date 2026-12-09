# 第三方组件说明

本安装包是 [Open WebUI](https://github.com/open-webui/open-webui) 的飞牛 fnOS 打包版本，**未修改上游任何代码**。

| 组件 | 版本 | 许可 |
| --- | --- | --- |
| Open WebUI | 0.14.0 | BSD-3-Clause + 品牌条款，全文见 `LICENSE.upstream` |
| CPython | 3.12.11（python-build-standalone） | PSF License |
| Torch | 2.15.0+cpu | BSD-3-Clause |
| 其余 240+ Python 依赖 | 见 `pylibs/*.dist-info/METADATA` | 各自许可 |
| all-MiniLM-L6-v2 | sentence-transformers 发布 | Apache-2.0 |

Open WebUI 的品牌条款要求保留其名称、标识与界面中的版权声明，本包未做任何替换或隐藏。
如需二次分发，请一并保留本文件与 `LICENSE.upstream`。

根目录的 `LICENSE` 仅覆盖打包脚本本身。