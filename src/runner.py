#!/usr/bin/env python3
"""Open WebUI 在飞牛 FPK 里的启动入口。

等价于官方 `open-webui serve`，只是不依赖 pip 生成的 console_scripts
（那些脚本的 shebang 写死了构建机的绝对路径，装到 NAS 上会失效）。

用法: python runner.py serve --host 0.0.0.0 --port 5002
"""

from open_webui import app

if __name__ == "__main__":
    app()