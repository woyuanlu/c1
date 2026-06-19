@echo off
chcp 65001 >nul 2>&1
setlocal enabledelayedexpansion

:: AI 简历优化助手 - Windows 启动脚本
:: 自动检查环境、安装依赖、初始化数据库并启动服务

echo.
echo ========================================
echo   AI 简历优化助手 - 启动脚本
echo ========================================
echo.

:: 1. 检查 Python 版本
echo [1/5] 检查 Python 环境...
python --version >nul 2>&1
if errorlevel 1 (
    echo [错误] 未找到 Python，请先安装 Python 3.10+
    echo 下载地址: https://www.python.org/downloads/
    pause
    exit /b 1
)

:: 获取 Python 版本并检查是否 >= 3.10
for /f "tokens=2" %%i in ('python --version 2^>^&1') do set PYTHON_VERSION=%%i
for /f "tokens=1,2 delims=." %%a in ("%PYTHON_VERSION%") do (
    set MAJOR=%%a
    set MINOR=%%b
)

if %MAJOR% LSS 3 (
    echo [错误] Python 版本过低: %PYTHON_VERSION%，需要 3.10+
    pause
    exit /b 1
)
if %MAJOR% EQU 3 if %MINOR% LSS 10 (
    echo [错误] Python 版本过低: %PYTHON_VERSION%，需要 3.10+
    pause
    exit /b 1
)
echo [OK] Python %PYTHON_VERSION%

:: 2. 检查并安装依赖
echo.
echo [2/5] 检查项目依赖...
if not exist "requirements.txt" (
    echo [错误] 未找到 requirements.txt 文件
    pause
    exit /b 1
)

:: 检查是否已安装 FastAPI（作为依赖是否安装的标志）
python -c "import fastapi" >nul 2>&1
if errorlevel 1 (
    echo [INFO] 正在安装依赖...
    pip install -r requirements.txt
    if errorlevel 1 (
        echo [错误] 依赖安装失败
        pause
        exit /b 1
    )
    echo [OK] 依赖安装完成
) else (
    echo [OK] 依赖已安装
)

:: 3. 初始化数据库
echo.
echo [3/5] 初始化数据库...
if not exist "backend\database.py" (
    echo [错误] 未找到 backend\database.py
    pause
    exit /b 1
)

:: 检查数据库文件是否存在，不存在则初始化
if not exist "*.db" (
    python -m backend.database init
    if errorlevel 1 (
        echo [警告] 数据库初始化可能失败，继续尝试启动...
    ) else (
        echo [OK] 数据库初始化完成
    )
) else (
    echo [OK] 数据库已存在
)

:: 4. 创建必要的目录
echo.
echo [4/5] 检查目录结构...
if not exist "knowledge_base" mkdir knowledge_base
if not exist "knowledge_base\industry_best_practices" mkdir knowledge_base\industry_best_practices
if not exist "knowledge_base\resume_templates" mkdir knowledge_base\resume_templates
if not exist "knowledge_base\optimization_cases" mkdir knowledge_base\optimization_cases
if not exist "knowledge_base\jd_keywords" mkdir knowledge_base\jd_keywords
echo [OK] 目录结构完整

:: 5. 检查端口占用
echo.
echo [5/6] 检查端口 8000 是否被占用...
netstat -ano | findstr ":8000 " | findstr "LISTENING" >nul 2>&1
if not errorlevel 1 (
    echo [警告] 端口 8000 已被占用
    echo [INFO] 请手动关闭占用端口 8000 的程序，或使用其他端口
    echo [INFO] 查占用进程: netstat -ano ^| findstr ":8000"
    echo.
    set /p CONTINUE="是否继续尝试启动? (Y/N): "
    if /i not "!CONTINUE!"=="Y" (
        pause
        exit /b 1
    )
) else (
    echo [OK] 端口 8000 可用
)

:: 6. 启动后端服务
echo.
echo [6/6] 启动后端服务...
echo.
echo ========================================
echo   服务启动中...
echo   前端页面: http://localhost:8000
echo   API 文档: http://localhost:8000/docs
echo ========================================
echo.
echo 按 Ctrl+C 停止服务
echo.

:: 延迟 2 秒后打开浏览器（打开前端页面）
start /b cmd /c "timeout /t 2 /nobreak >nul && start http://localhost:8000"

:: 启动 uvicorn
python -m uvicorn backend.main:app --reload --host 0.0.0.0 --port 8000

pause
