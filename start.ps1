# AI 简历优化助手 - PowerShell 启动脚本
# 自动检查环境、安装依赖、初始化数据库并启动服务

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  AI 简历优化助手 - 启动脚本" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 1. 检查 Python 版本
Write-Host "[1/5] 检查 Python 环境..." -ForegroundColor Yellow
try {
    $pythonVersion = python --version 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "Python not found"
    }

    # 解析版本号
    if ($pythonVersion -match "Python (\d+)\.(\d+)\.(\d+)") {
        $major = [int]$Matches[1]
        $minor = [int]$Matches[2]
        $patch = [int]$Matches[3]
        $versionStr = "$major.$minor.$patch"

        if ($major -lt 3 -or ($major -eq 3 -and $minor -lt 10)) {
            Write-Host "[错误] Python 版本过低: $versionStr，需要 3.10+" -ForegroundColor Red
            Write-Host "下载地址: https://www.python.org/downloads/" -ForegroundColor Yellow
            Read-Host "按 Enter 退出"
            exit 1
        }

        Write-Host "[OK] Python $versionStr" -ForegroundColor Green
    } else {
        Write-Host "[警告] 无法解析 Python 版本: $pythonVersion" -ForegroundColor Yellow
    }
} catch {
    Write-Host "[错误] 未找到 Python，请先安装 Python 3.10+" -ForegroundColor Red
    Write-Host "下载地址: https://www.python.org/downloads/" -ForegroundColor Yellow
    Read-Host "按 Enter 退出"
    exit 1
}

# 2. 检查并安装依赖
Write-Host ""
Write-Host "[2/5] 检查项目依赖..." -ForegroundColor Yellow

if (-not (Test-Path "requirements.txt")) {
    Write-Host "[错误] 未找到 requirements.txt 文件" -ForegroundColor Red
    Read-Host "按 Enter 退出"
    exit 1
}

# 检查是否已安装 FastAPI（作为依赖是否安装的标志）
try {
    python -c "import fastapi" 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw "FastAPI not installed"
    }
    Write-Host "[OK] 依赖已安装" -ForegroundColor Green
} catch {
    Write-Host "[INFO] 正在安装依赖..." -ForegroundColor Yellow
    pip install -r requirements.txt
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[错误] 依赖安装失败" -ForegroundColor Red
        Read-Host "按 Enter 退出"
        exit 1
    }
    Write-Host "[OK] 依赖安装完成" -ForegroundColor Green
}

# 3. 初始化数据库
Write-Host ""
Write-Host "[3/5] 初始化数据库..." -ForegroundColor Yellow

if (-not (Test-Path "backend\database.py")) {
    Write-Host "[错误] 未找到 backend\database.py" -ForegroundColor Red
    Read-Host "按 Enter 退出"
    exit 1
}

# 检查数据库文件是否存在，不存在则初始化
$dbFiles = Get-ChildItem -Filter "*.db" -ErrorAction SilentlyContinue
if (-not $dbFiles) {
    python -m backend.database init
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[警告] 数据库初始化可能失败，继续尝试启动..." -ForegroundColor Yellow
    } else {
        Write-Host "[OK] 数据库初始化完成" -ForegroundColor Green
    }
} else {
    Write-Host "[OK] 数据库已存在" -ForegroundColor Green
}

# 4. 创建必要的目录
Write-Host ""
Write-Host "[4/5] 检查目录结构..." -ForegroundColor Yellow

$directories = @(
    "knowledge_base",
    "knowledge_base\industry_best_practices",
    "knowledge_base\resume_templates",
    "knowledge_base\optimization_cases",
    "knowledge_base\jd_keywords"
)

foreach ($dir in $directories) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Write-Host "[INFO] 创建目录: $dir" -ForegroundColor Gray
    }
}
Write-Host "[OK] 目录结构完整" -ForegroundColor Green

# 5. 启动后端服务
Write-Host ""
Write-Host "[5/5] 启动后端服务..." -ForegroundColor Yellow
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  服务启动中..." -ForegroundColor Cyan
Write-Host "  前端页面: http://localhost:8000" -ForegroundColor Cyan
Write-Host "  API 文档: http://localhost:8000/docs" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "按 Ctrl+C 停止服务" -ForegroundColor Gray
Write-Host ""

# 延迟 2 秒后打开浏览器（打开前端页面）
Start-Job -ScriptBlock {
    Start-Sleep -Seconds 2
    Start-Process "http://localhost:8000"
} | Out-Null

# 启动 uvicorn
python -m uvicorn backend.main:app --reload --host 0.0.0.0 --port 8000
