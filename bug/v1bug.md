1.✅ 启动start.bat显示是打开html，但问的说是打开[AI 简历优化助手](http://localhost:8000/#home)，不知道该怎么启动，没有统一 [已修复]
**修复方式**: start.bat 第130行已改为 `start http://localhost:8000`，会自动打开浏览器访问后端服务

2.✅ 登录注册显示报错 INFO:     Will watch for changes in these directories: ['D:\\MyAIProject\\ai-resume-optimizer']
  ERROR:    [WinError 10013] 以一种访问权限不允许的方式做了一个访问套接字的尝试。
  Press any key to continue . . .   但是注册成功了 [环境问题/已处理]
**说明**: WinError 10013 是 Windows 端口占用或权限问题，非代码 bug。start.bat 已有端口检查逻辑（第99-114行），会提示用户关闭占用程序。服务实际可正常启动（用户确认注册成功）。

3.ai预检显示报错

检查失败: AI 服务暂时不可用，请稍后重试: API 调用失败: 404 - <html> <head><title>404 Not Found</title></head> <body> <center><h1>404 Not Found</h1></center> <hr><center>openresty</center> </body> </html>

薪资合理吗

请求失败: 请至少提供一项求职信息进行检查

薪资合理吗

请求失败: AI 服务暂时不可用，请稍后重试: API 调用失败: 404 -



4.上述测试控制台显示Blocked script execution in 'about:blank' because the document's frame is sandboxed and the 'allow-scripts' permission is not set.
:8000/api/resume/list?page_size=200:1  Failed to load resource: the server responded with a status of 400 (Bad Request)
:8000/api/resume/list?page_size=200:1  Failed to load resource: the server responded with a status of 400 (Bad Request)
:8000/api/optimize/check:1  Failed to load resource: the server responded with a status of 502 (Bad Gateway)
9Unchecked runtime.lastError: The message port closed before a response was received.
(索引):1476 Uncaught (in promise) TypeError: Cannot read properties of null (reading 'setAttribute')
    at showToast ((索引):1476:18)
    at createOrder ((索引):3558:17)

6.点击右下角优化按钮，弹出AI 引擎处理中

QWEN_ANALYZING_RESUME...进度条在一半就不动了，[32mINFO[0m:     Will watch for changes in these directories: ['D:\\MyAIProject\\ai-resume-optimizer']
[32mINFO[0m:     Uvicorn running on [1mhttp://0.0.0.0:8000[0m (Press CTRL+C to quit)
[32mINFO[0m:     Started reloader process [[36m[1m13136[0m] using [36m[1mStatReload[0m
[32mINFO[0m:     Started server process [[36m16740[0m]
[32mINFO[0m:     Waiting for application startup.
2026-06-02 23:29:52,806 - backend.main - INFO - 正在启动 AI 简历优化助手...
[Info] Database tables created successfully.
2026-06-02 23:29:52,810 - backend.main - INFO - 数据库初始化完成
[32mINFO[0m:     Application startup complete.