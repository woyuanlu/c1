# AI 简历优化助手 - 系统架构与开发规范

> 本文档为系统全量规范，可直接用于指导代码生成与迭代开发。

---

## 一、项目概述

### 1.1 产品定位

基于大语言模型的智能简历优化平台。用户上传原始简历（文本/图片），结合目标岗位 JD，由 AI 深度重构输出 ATS 友好型专业简历。系统内置专业知识库，每次优化自动积累学习，持续提升优化质量。

### 1.2 核心能力矩阵

| 能力 | 说明 |
|------|------|
| 简历智能优化 | STAR 原则重写、量化数据补全、JD 关键词匹配 |
| OCR 图片识别 | 上传纸质简历/截图，自动提取文字 |
| 专业知识库 | 积累行业最佳实践，每次优化结果回流学习 |
| 用户体系 | 注册/登录/个人中心，简历历史管理 |
| AI 模型 | 使用 Qwen3.7-Max（多模态+中文优化） |
| 结果导出 | HTML 预览、打印/保存 PDF |

---

## 二、技术栈

### 2.1 前端

| 技术 | 版本/来源 | 用途 |
|------|----------|------|
| HTML5 + CSS3 | - | 页面结构 |
| Tailwind CSS | CDN | 样式框架 |
| Lucide Icons | CDN | 图标库 |
| JavaScript (原生) | ES6+ | 交互逻辑 |

### 2.2 后端

| 技术 | 用途 |
|------|------|
| Python 3.10+ | 后端语言 |
| FastAPI | Web 框架，提供 RESTful API |
| SQLAlchemy + Alembic | ORM + 数据库迁移 |
| SQLite (开发) / PostgreSQL (生产) | 数据存储 |
| JWT (python-jose) | 用户认证 |
| bcrypt (passlib) | 密码哈希 |
| Pillow + 多模态 API | 图片 OCR |

### 2.3 大模型 API

通过 `settings.json` 配置，使用 Anthropic 兼容协议调用：

```json
{
  "env": {
    "ANTHROPIC_AUTH_TOKEN": "<API_KEY>",
    "ANTHROPIC_BASE_URL": "https://dashscope.aliyuncs.com/compatible-mode/v1",
    "ANTHROPIC_MODEL": "qwen3.7-max",
    "ANTHROPIC_DEFAULT_SONNET_MODEL": "qwen3.7-max",
    "ANTHROPIC_DEFAULT_OPUS_MODEL": "qwen3.7-max",
    "ANTHROPIC_DEFAULT_HAIKU_MODEL": "qwen3.7-max",
    "CLAUDE_CODE_SUBAGENT_MODEL": "qwen3.7-max",
    "API_TIMEOUT_MS": "3000000"
  }
}
```

- **协议**：Anthropic Messages API 兼容格式（DashScope Compatible Mode）
- **Base URL**：`https://dashscope.aliyuncs.com/compatible-mode/v1`（阿里云百炼兼容模式端点）
- **使用模型**：`qwen3.7-max`（通义千问 3.7 Max，多模态+中文优化，适合简历场景）
- **超时设置**：3000 秒（长文本优化需要较长时间）

---

## 三、系统架构

### 3.1 整体架构图

```
┌─────────────────────────────────────────────────────────────────┐
│                         用户浏览器                               │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────────────┐   │
│  │ 登录注册  │ │ 简历上传  │ │ 优化配置  │ │ 结果预览/导出    │   │
│  └────┬─────┘ └────┬─────┘ └────┬─────┘ └───────┬──────────┘   │
│       │            │            │                │              │
└───────┼────────────┼────────────┼────────────────┼──────────────┘
        │            │            │                │
        ▼            ▼            ▼                ▼
┌─────────────────────────────────────────────────────────────────┐
│                    FastAPI 后端服务                               │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────────────┐   │
│  │ Auth API │ │ Resume   │ │ Optimize │ │ Knowledge Base   │   │
│  │ 认证模块  │ │ 简历模块  │ │ 优化模块  │ │ 知识库模块       │   │
│  └────┬─────┘ └────┬─────┘ └────┬─────┘ └───────┬──────────┘   │
│       │            │            │                │              │
│  ┌────┴────────────┴────────────┴────────────────┴──────────┐   │
│  │              SQLAlchemy ORM / 数据访问层                    │   │
│  └──────────────────────────┬────────────────────────────────┘   │
└─────────────────────────────┼───────────────────────────────────┘
                              │
        ┌─────────────────────┼─────────────────────┐
        ▼                     ▼                     ▼
┌──────────────┐    ┌──────────────────┐    ┌──────────────┐
│   SQLite/PG  │    │  LLM API (外部)   │    │  文件存储     │
│   数据库      │    │  DashScope       │    │  简历图片/PDF │
└──────────────┘    └──────────────────┘    └──────────────┘
```

### 3.2 目录结构

```
ai-resume-optimizer/
├── AGENTS.md                    # 本文件 - 系统规范
├── settings.json                # LLM API 配置
├── docs/
│   ├── 用户画像分析.md
│   └── 功能性需求分析.md
├── frontend/
│   ├── index.html               # 主页面（含登录/注册/简历优化）
│   └── assets/
│       ├── css/
│       └── js/
├── backend/
│   ├── main.py                  # FastAPI 入口
│   ├── config.py                # 配置管理（读取 settings.json）
│   ├── database.py              # 数据库连接与会话
│   ├── models/                  # SQLAlchemy 模型
│   │   ├── __init__.py
│   │   ├── user.py              # 用户模型
│   │   ├── resume.py            # 简历模型
│   │   └── knowledge.py         # 知识库模型
│   ├── schemas/                 # Pydantic 请求/响应模型
│   │   ├── __init__.py
│   │   ├── auth.py
│   │   ├── resume.py
│   │   ├── knowledge.py
│   │   └── payment.py           # 支付/点数相关
│   ├── routers/                 # API 路由
│   │   ├── __init__.py
│   │   ├── auth.py              # /api/auth/*
│   │   ├── resume.py            # /api/resume/*
│   │   ├── optimize.py          # /api/optimize
│   │   ├── knowledge.py         # /api/knowledge/*
│   │   ├── payment.py           # /api/payment/*, /api/wallet/*
│   │   └── jobs.py              # /api/jobs/*（Phase 2+）
│   ├── services/                # 业务逻辑
│   │   ├── __init__.py
│   │   ├── auth_service.py      # 认证服务
│   │   ├── llm_service.py       # LLM 调用封装
│   │   ├── ocr_service.py       # OCR 图片识别
│   │   ├── optimize_service.py  # 简历优化核心逻辑
│   │   ├── knowledge_service.py # 知识库管理
│   │   ├── payment_service.py   # 支付/点数服务
│   │   └── job_search_service.py # 岗位搜索（Phase 2+）
│   ├── prompts/                 # Prompt 模板
│   │   ├── system_prompt.py     # 系统角色提示词
│   │   ├── optimize_prompt.py   # 优化任务提示词
│   │   └── knowledge_prompt.py  # 知识库提取提示词
│   └── utils/
│       ├── __init__.py
│       ├── security.py          # JWT / 密码工具
│       └── text_cleaner.py      # AI 输出清洗
├── knowledge_base/              # 专业知识库（Markdown/JSON 文件）
│   ├── industry_best_practices/ # 行业最佳实践
│   ├── resume_templates/        # 简历模板库
│   ├── optimization_cases/      # 优化案例库（每次优化自动积累）
│   └── jd_keywords/             # JD 关键词库
├── requirements.txt
└── README.md
```

---

## 四、数据库设计

### 4.1 用户表 (users)

```sql
CREATE TABLE users (
    id            INTEGER PRIMARY KEY AUTOINCREMENT,
    username      VARCHAR(50)  NOT NULL UNIQUE,
    email         VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    avatar_url    VARCHAR(255) DEFAULT NULL,
    created_at    DATETIME     DEFAULT CURRENT_TIMESTAMP,
    updated_at    DATETIME     DEFAULT CURRENT_TIMESTAMP,
    last_login    DATETIME     DEFAULT NULL,
    is_active     BOOLEAN      DEFAULT TRUE
);
```

### 4.2 简历表 (resumes)

```sql
CREATE TABLE resumes (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id         INTEGER      NOT NULL,
    title           VARCHAR(100) NOT NULL,          -- 简历标题，如"张三_前端工程师_20260528"
    original_text   TEXT         NOT NULL,           -- 原始简历文本
    optimized_text  TEXT,                            -- 优化后的 HTML
    target_city     VARCHAR(50),                     -- 目标城市
    target_salary   VARCHAR(50),                     -- 期望薪资
    target_jd       TEXT,                            -- 目标岗位 JD
    extra_details   TEXT,                            -- 补充细节
    model_used      VARCHAR(100),                    -- 使用的模型
    status          VARCHAR(20)  DEFAULT 'pending',  -- pending/processing/completed/failed
    version         INTEGER      DEFAULT 1,          -- 版本号，同一简历多次优化递增
    parent_id       INTEGER      DEFAULT NULL,       -- 关联原始简历（用于版本追踪）
    optimization_score FLOAT     DEFAULT NULL,       -- AI 评估的优化分数 (0-100)
    star_rewrites   INTEGER      DEFAULT 0,          -- STAR 原则重写段落数
    quantifications INTEGER      DEFAULT 0,          -- 补充的量化数据个数
    keywords_matched INTEGER     DEFAULT 0,          -- 匹配的 JD 关键词数量
    created_at      DATETIME     DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id)   REFERENCES users(id),
    FOREIGN KEY (parent_id) REFERENCES resumes(id)
);
```

### 4.3 知识库条目表 (knowledge_entries)

```sql
CREATE TABLE knowledge_entries (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    category        VARCHAR(50)  NOT NULL,           -- 分类：industry_practice/resume_template/optimization_case/jd_keyword
    title           VARCHAR(200) NOT NULL,
    content         TEXT         NOT NULL,           -- 知识内容（Markdown 格式）
    source          VARCHAR(50)  DEFAULT 'system',   -- 来源：system/manual/auto_extract
    resume_id       INTEGER      DEFAULT NULL,       -- 关联的简历（auto_extract 时有值）
    industry        VARCHAR(50)  DEFAULT NULL,       -- 行业标签
    job_title       VARCHAR(100) DEFAULT NULL,       -- 岗位标签
    tags            TEXT         DEFAULT NULL,        -- JSON 数组，额外标签
    status          VARCHAR(20)  DEFAULT 'active',   -- 状态：active/review_needed/archived
    usage_count     INTEGER      DEFAULT 0,          -- 被引用次数
    effectiveness   FLOAT        DEFAULT 0.0,        -- 效果评分（基于用户反馈）
    created_at      DATETIME     DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME     DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (resume_id) REFERENCES resumes(id)
);
```

### 4.4 用户反馈表 (user_feedback)

```sql
CREATE TABLE user_feedback (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id         INTEGER      NOT NULL,
    resume_id       INTEGER      NOT NULL,
    rating          INTEGER      CHECK(rating BETWEEN 1 AND 5),  -- 1-5 星评分
    comment         TEXT,                                         -- 文字反馈
    created_at      DATETIME     DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id)  REFERENCES users(id),
    FOREIGN KEY (resume_id) REFERENCES resumes(id)
);
```

### 4.5 用户钱包表 (user_wallets)

```sql
CREATE TABLE user_wallets (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id         INTEGER NOT NULL UNIQUE,
    balance         INTEGER DEFAULT 0,          -- 当前点数余额
    total_recharged INTEGER DEFAULT 0,          -- 累计充值点数
    total_consumed  INTEGER DEFAULT 0,          -- 累计消费点数
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);
```

### 4.6 点数流水表 (point_transactions)

```sql
CREATE TABLE point_transactions (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id         INTEGER NOT NULL,
    amount          INTEGER NOT NULL,           -- 变动数量（正数=收入，负数=支出）
    balance_after   INTEGER NOT NULL,           -- 变动后余额
    type            VARCHAR(20) NOT NULL,       -- 类型：gift/recharge/consume/refund
    description     VARCHAR(200),               -- 变动描述
    reference_id    VARCHAR(50) DEFAULT NULL,   -- 关联订单号或简历ID
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);
```

### 4.7 充值订单表 (payment_orders)

```sql
CREATE TABLE payment_orders (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    order_no        VARCHAR(50) NOT NULL UNIQUE,  -- 订单号
    user_id         INTEGER NOT NULL,
    amount_cents    INTEGER NOT NULL,              -- 支付金额（分）
    points          INTEGER NOT NULL,              -- 获得点数
    status          VARCHAR(20) DEFAULT 'pending', -- pending/paid/expired/refunded
    paid_at         DATETIME DEFAULT NULL,
    expire_at       DATETIME NOT NULL,             -- 订单过期时间（15分钟）
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);
```

---

## 五、API 接口规范

### 5.1 认证模块 `/api/auth`

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| POST | `/api/auth/register` | 用户注册 | 否 |
| POST | `/api/auth/login` | 用户登录，返回 JWT | 否 |
| GET  | `/api/auth/me` | 获取当前用户信息 | 是 |
| PUT  | `/api/auth/me` | 更新用户信息 | 是 |
| POST | `/api/auth/refresh` | 刷新 Token | 是 |

**注册请求体：**
```json
{
  "username": "zhangsan",
  "email": "zhangsan@example.com",
  "password": "SecurePass123!"
}
```

**登录响应：**
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIs...",
  "token_type": "bearer",
  "user": {
    "id": 1,
    "username": "zhangsan",
    "email": "zhangsan@example.com"
  }
}
```

### 5.2 简历模块 `/api/resume`

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| POST | `/api/resume/upload` | 上传简历（文本/图片） | 是 |
| GET  | `/api/resume/list` | 获取用户简历列表（分页） | 是 |
| GET  | `/api/resume/{id}` | 获取单个简历详情 | 是 |
| PUT  | `/api/resume/{id}` | 更新简历内容 | 是 |
| DELETE | `/api/resume/{id}` | 删除简历 | 是 |
| GET  | `/api/resume/{id}/versions` | 获取简历版本历史 | 是 |
| POST | `/api/resume/{id}/feedback` | 提交优化反馈 | 是 |

**简历列表响应：**
```json
{
  "total": 15,
  "page": 1,
  "page_size": 10,
  "items": [
    {
      "id": 1,
      "title": "张三_前端工程师_20260528",
      "status": "completed",
      "version": 2,
      "optimization_score": 87.5,
      "created_at": "2026-05-28T10:30:00Z"
    }
  ]
}
```

### 5.3 优化模块 `/api/optimize`

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| POST | `/api/optimize` | 执行简历优化 | 是 |

**请求体 (multipart/form-data)：**
```
file: File (选填，JPG/PNG 图片)
text: string (选填，简历文本)
city: string (选填)
salary: string (选填)
jd: string (选填)
details: string (选填)
strength: int (选填，1-5，优化强度，默认 3)
```

> 模型固定使用 `qwen3.7-max`，通过后端 `settings.json` 配置。

**响应：**
```json
{
  "resume_id": 42,
  "optimized_html": "<html>...</html>",
  "optimization_score": 87.5,
  "changes_summary": [
    "使用 STAR 原则重写了 3 段工作经历",
    "补充了 5 处量化数据",
    "匹配 JD 关键词 12 个"
  ],
  "knowledge_extracted": 3
}
```

### 5.4 知识库模块 `/api/knowledge`

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| GET  | `/api/knowledge/list` | 知识库条目列表（分页+筛选） | 是 |
| GET  | `/api/knowledge/{id}` | 单条知识详情 | 是 |
| POST | `/api/knowledge` | 手动添加知识条目 | 是 |
| PUT  | `/api/knowledge/{id}` | 更新知识条目 | 是 |
| DELETE | `/api/knowledge/{id}` | 删除知识条目 | 是 |
| GET  | `/api/knowledge/stats` | 知识库统计 | 是 |
| POST | `/api/knowledge/import` | 批量导入 Markdown/JSON 文件 | 是 |
| GET  | `/api/knowledge/export` | 导出全部知识为压缩包 | 是 |

### 5.5 支付模块 `/api/payment`、`/api/wallet`

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| GET | `/api/wallet` | 获取当前用户点数余额 | 是 |
| GET | `/api/wallet/transactions` | 点数流水记录（分页） | 是 |
| GET | `/api/payment/packages` | 获取可用充值套餐 | 是 |
| POST | `/api/payment/create` | 创建充值订单 | 是 |
| GET | `/api/payment/orders` | 用户订单列表（分页） | 是 |
| POST | `/api/payment/{order_no}/confirm` | 确认支付（模拟） | 是 |
| POST | `/api/payment/{order_no}/cancel` | 取消订单 | 是 |

> 点数系统详见 [payment_spec.md](docs/payment_spec.md)。

### 5.6 AI 预检模块 `/api/optimize/check`

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| POST | `/api/optimize/check` | AI 预检：检查填写信息合理性 | 是 |

**功能说明：** 用户填写完求职信息后，点击"AI 检查"按钮，系统将信息发送给大模型进行合理性检查，在右侧对话框显示建议。支持多轮对话。

**检查内容：** 薪资合理性、城市匹配、岗位匹配、信息完整性、经验匹配、学历匹配。

### 5.7 对话微调模块 `/api/optimize/chat`

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| POST | `/api/optimize/chat` | 对话微调：根据用户反馈修改简历 | 是 |

**功能说明：** 用户对优化结果不满意时，可在底部对话框输入修改需求，系统调用大模型进行针对性修改。不额外消耗点数，最多 10 轮，生成后 24 小时内有效。

### 5.8 岗位搜索模块 `/api/jobs`（Phase 2+）

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| GET | `/api/jobs/search` | 搜索目标岗位 JD | 是 |

**功能说明：** 系统内置岗位搜索引擎，可从主流招聘平台获取岗位 JD，帮助用户精准定位目标岗位要求。搜索结果包含岗位名称、公司、薪资、JD 内容、关键词等。

---

## 六、专业知识库设计

### 6.1 知识库分类体系

```
knowledge_base/
├── industry_best_practices/       # 行业最佳实践
│   ├── tech_resume_rules.md       # 技术岗简历规范
│   ├── finance_resume_rules.md    # 金融岗简历规范
│   ├── marketing_resume_rules.md  # 市场岗简历规范
│   ├── design_resume_rules.md     # 设计岗简历规范
│   └── general_resume_rules.md    # 通用简历规范
├── resume_templates/              # 简历模板库
│   ├── ats_friendly_template.md   # ATS 友好模板
│   ├── senior_engineer_template.md
│   ├── fresh_graduate_template.md
│   └── career_switch_template.md
├── optimization_cases/            # 优化案例（自动积累）
│   ├── case_001_frontend_senior.md
│   ├── case_002_product_manager.md
│   └── ...
└── jd_keywords/                   # JD 关键词库（自动积累）
    ├── frontend_keywords.json
    ├── backend_keywords.json
    ├── product_keywords.json
    └── ...
```

### 6.2 知识自动积累机制

每次简历优化完成后，系统自动执行知识提取流程：

```
用户提交简历 + JD
        │
        ▼
   AI 优化简历 ──────────────────────┐
        │                           │
        ▼                           ▼
   返回优化结果               知识提取 Prompt
        │                           │
        ▼                           ▼
   用户查看/反馈              AI 提取知识点
        │                           │
        ▼                           ▼
   反馈评分                   存入 knowledge_entries 表
   (1-5 星)                         │
        │                           ▼
        ▼                   更新 effectiveness 评分
   更新知识条目
   效果评分
```

**知识提取 Prompt 示例：**
```
你是简历优化知识管理专家。分析以下简历优化的 前后对比，提取可复用的知识点：

## 原始简历
{original_text}

## 优化后简历
{optimized_text}

## 目标 JD
{jd}

请提取以下知识点（JSON 格式）：
1. industry_best_practice: 行业简历写作最佳实践
2. jd_keywords: JD 中的高频关键词
3. optimization_pattern: 有效的优化模式/技巧
4. quantification_examples: 优秀的量化描述案例

每个知识点包含 title, content, tags 字段。
```

### 6.3 知识库使用时机

在简历优化 Prompt 中注入相关知识：

```
系统角色：资深简历优化顾问

## 参考知识库（以下是与当前优化任务相关的历史最佳实践）
{knowledge_context}

## 优化任务
用户原始简历：{original_text}
目标岗位 JD：{jd}
补充信息：{details}

## 优化要求
1. 强制使用 STAR 原则重写工作经历
2. 补充量化数据（数字、百分比、金额）
3. 匹配 JD 关键词，提升 ATS 通过率
4. 输出格式为纯 HTML，黑白极简风格
5. 保持信息真实性，不虚构经历
6. 参考知识库中的最佳实践和优化模式
```

### 6.4 知识库文件格式

**行业最佳实践示例 (`tech_resume_rules.md`)：**
```markdown
# 技术岗简历最佳实践

## 通用规则
- 使用 STAR 原则描述项目经历
- 量化技术成果（性能提升百分比、用户规模、代码覆盖率）
- 突出技术栈与 JD 的匹配度
- 避免使用"精通"除非有充分佐证

## 量化数据模板
- "优化接口响应时间从 500ms 降至 80ms，提升 84%"
- "主导重构核心模块，代码量减少 30%，测试覆盖率从 45% 提升至 92%"
- "负责日均 1000 万 PV 的系统架构设计与维护"
```

**JD 关键词示例 (`frontend_keywords.json`)：**
```json
{
  "category": "frontend",
  "keywords": [
    {"term": "React", "weight": 0.9, "aliases": ["React.js", "ReactJS"]},
    {"term": "TypeScript", "weight": 0.85, "aliases": ["TS"]},
    {"term": "性能优化", "weight": 0.8, "aliases": ["Performance", "首屏加载"]},
    {"term": "组件化", "weight": 0.75, "aliases": ["Component", "模块化"]}
  ]
}
```

---

## 七、用户认证系统

### 7.1 认证流程

```
┌──────────┐     POST /api/auth/register      ┌──────────┐
│  注册页面  │ ────────────────────────────────▶ │  后端     │
│          │     {username, email, password}    │          │
└──────────┘                                   │ 验证唯一性│
                                               │ bcrypt哈希│
                                               │ 存入DB   │
                                               └────┬─────┘
                                                    │ 返回 JWT
┌──────────┐     POST /api/auth/login         ┌────▼─────┐
│  登录页面  │ ────────────────────────────────▶ │  后端     │
│          │     {email, password}             │ 验证密码  │
└──────────┘                                   │ 生成 JWT  │
                                               └────┬─────┘
                                                    │
                                                    ▼
                                          localStorage 存储 Token
                                          后续请求 Header 携带:
                                          Authorization: Bearer <token>
```

### 7.2 JWT 配置

```python
# config.py
JWT_SECRET_KEY = "your-secret-key-change-in-production"
JWT_ALGORITHM = "HS256"
JWT_EXPIRE_MINUTES = 1440  # 24 小时
```

### 7.3 前端页面结构

**登录/注册页面：**
- 双 Tab 切换：登录 | 注册
- 登录：邮箱 + 密码
- 注册：用户名 + 邮箱 + 密码 + 确认密码
- 表单前端校验 + 后端校验
- 登录成功后跳转到主页面
- Token 存储在 localStorage（httpOnly Cookie 更安全，但纯前端项目用 localStorage 更简单）

**个人中心页面：**
- 用户头像、用户名、邮箱展示
- 修改密码
- 简历历史列表
- 知识库贡献统计

---

## 八、前端页面设计

### 8.1 页面路由（单页应用，JS 切换）

| 页面 | 路由 | 说明 |
|------|------|------|
| 登录/注册 | `#login` | 未登录默认页 |
| 简历优化 | `#home` | 主功能页（上传 + 填写 + AI 预检） |
| 生成结果 | `#result/{id}` | 优化结果展示 + 对话微调 |
| 简历历史 | `#history` | 历史简历列表 |
| 简历详情 | `#resume/{id}` | 单个简历详情+版本 |
| 知识库 | `#knowledge` | 浏览知识库 |
| 个人中心 | `#profile` | 用户设置 + 点数余额 + 充值入口 |
| 钱包中心 | `#wallet` | 点数余额、充值、流水记录 |

### 8.2 页面布局规范

**登录/注册页：**
- 居中卡片式布局
- 深色玻璃拟态风格（与现有 index.html 一致）
- 品牌 Logo + 标语
- 表单输入框使用 `dark-input` 样式
- 主按钮使用 `glow-btn` 样式

**主页面（简历优化）：**
- 保留现有 `index.html` 的 12 栏布局
- 顶部导航增加：用户名、点数余额、历史、知识库、退出登录
- 左侧 8 栏：上传 + 多维定向优化（含岗位搜索按钮）
- 右侧 4 栏：引擎配置 + AI 预检对话框 + 操作按钮（开始优化，消耗 1 点）

**生成结果页：**
- 左侧：简历详情解析（优化分数、修改统计、优缺点对比）
- 右侧：优化后简历预览（HTML 渲染）
- 底部：对话微调框（不额外消耗点数，最多 10 轮，24 小时有效）
- 操作按钮：保存 PDF / 保存 Word / 复制 HTML

**历史简历页：**
- 卡片列表布局
- 每张卡片展示：标题、创建时间、优化分数、状态
- 支持搜索/筛选（按时间、分数、关键词）
- 点击进入详情页

### 8.3 响应式断点

| 断点 | 布局 |
|------|------|
| >= 1024px (lg) | 双栏布局（8+4） |
| >= 768px (md) | 单栏宽布局 |
| < 768px | 单栏窄布局，堆叠排列 |

---

## 九、Prompt 工程规范

### 9.1 系统角色 Prompt

```
你是一位拥有 15 年经验的资深简历优化顾问，精通以下领域：
- 各行业（互联网/金融/医疗/教育/制造）的简历写作规范
- ATS（Applicant Tracking System）简历筛选算法的关键词匹配逻辑
- STAR 原则（Situation-Task-Action-Result）的深度应用
- 量化数据的提炼与包装技巧
- 不同职级（初级/中级/高级/管理层）的简历差异化策略

你的核心原则：
1. 真实性：绝不虚构经历，只优化表达方式
2. 针对性：根据目标 JD 定制优化方向
3. 数据化：尽可能将模糊描述转化为量化数据
4. 结构化：输出清晰、层次分明的简历结构
5. ATS 友好：确保关键词密度和格式兼容主流 ATS 系统
```

### 9.2 优化任务 Prompt

```
请对以下简历进行深度优化：

## 原始简历内容
{original_text}

## 目标岗位 JD
{jd}

## 求职意向
- 目标城市：{city}
- 期望薪资：{salary}

## 补充信息
{details}

## 参考知识库
{knowledge_context}

## 优化要求
1. 使用 STAR 原则重写每段工作/项目经历
2. 为每段经历补充至少 1 个量化数据（百分比、金额、数量等）
3. 提取 JD 中的核心关键词，在简历中自然融入
4. 个人信息模块：姓名、联系方式、求职意向
5. 教育背景模块：学校、专业、学历、时间
6. 工作/项目经历模块：STAR 格式，倒序排列
7. 技能模块：与 JD 匹配的技能优先展示
8. 输出为纯 HTML，白底黑字，适合 A4 打印
9. 使用语义化 HTML 标签（h1/h2/h3/p/ul/li）
10. 不要使用任何 CSS 框架，使用内联样式控制排版
```

### 9.3 知识提取 Prompt

```
分析以下简历优化的前后对比，提取可复用的优化知识点：

原始简历：{original_text}
优化后：{optimized_text}
目标 JD：{jd}
用户反馈评分：{rating}/5

请以 JSON 格式返回提取的知识点：
{
  "patterns": [
    {
      "type": "quantification|star_rewrite|keyword_match|structure",
      "title": "知识点标题",
      "content": "详细描述",
      "before_example": "优化前的表述",
      "after_example": "优化后的表述",
      "tags": ["前端", "性能优化"]
    }
  ],
  "jd_keywords": ["关键词1", "关键词2"],
  "industry": "推断的行业",
  "job_level": "junior|mid|senior|lead"
}
```

---

## 十、LLM 调用服务封装

### 10.1 调用接口封装

```python
# services/llm_service.py
import httpx
import json

class LLMService:
    def __init__(self, config):
        self.base_url = config.ANTHROPIC_BASE_URL
        self.api_key = config.ANTHROPIC_AUTH_TOKEN
        self.default_model = config.ANTHROPIC_MODEL
        self.timeout = int(config.API_TIMEOUT_MS) / 1000

    async def chat(self, messages: list, model: str = None, temperature: float = 0.7) -> str:
        """调用 OpenAI Chat Completions 兼容 API（DashScope Compatible Mode）"""
        model = model or self.default_model
        async with httpx.AsyncClient(timeout=self.timeout) as client:
            response = await client.post(
                f"{self.base_url}/chat/completions",
                headers={
                    "Authorization": f"Bearer {self.api_key}",
                    "Content-Type": "application/json"
                },
                json={
                    "model": model,
                    "max_tokens": 8192,
                    "temperature": temperature,
                    "messages": messages
                }
            )
            response.raise_for_status()
            data = response.json()
            return data["choices"][0]["message"]["content"]

    async def optimize_resume(self, original_text, jd, city, salary, details, knowledge_context):
        """简历优化主流程"""
        system_prompt = self._build_system_prompt(knowledge_context)
        user_prompt = self._build_optimize_prompt(original_text, jd, city, salary, details)
        return await self.chat([
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": user_prompt}
        ])

    async def extract_knowledge(self, original, optimized, jd, rating):
        """知识提取"""
        prompt = self._build_knowledge_prompt(original, optimized, jd, rating)
        result = await self.chat([
            {"role": "user", "content": prompt}
        ], temperature=0.3)
        return json.loads(result)
```

### 10.2 配置读取

```python
# config.py
import json
import os

class Settings:
    def __init__(self, settings_path="settings.json"):
        with open(settings_path, "r", encoding="utf-8") as f:
            config = json.load(f)
        env = config.get("env", {})

        self.ANTHROPIC_AUTH_TOKEN = os.getenv("ANTHROPIC_AUTH_TOKEN", env.get("ANTHROPIC_AUTH_TOKEN", ""))
        self.ANTHROPIC_BASE_URL = os.getenv("ANTHROPIC_BASE_URL", env.get("ANTHROPIC_BASE_URL", ""))
        self.ANTHROPIC_MODEL = os.getenv("ANTHROPIC_MODEL", env.get("ANTHROPIC_MODEL", ""))
        self.ANTHROPIC_DEFAULT_SONNET_MODEL = env.get("ANTHROPIC_DEFAULT_SONNET_MODEL", "")
        self.ANTHROPIC_DEFAULT_OPUS_MODEL = env.get("ANTHROPIC_DEFAULT_OPUS_MODEL", "")
        self.ANTHROPIC_DEFAULT_HAIKU_MODEL = env.get("ANTHROPIC_DEFAULT_HAIKU_MODEL", "")
        self.API_TIMEOUT_MS = int(env.get("API_TIMEOUT_MS", "300000"))

settings = Settings()
```

---

## 十一、安全规范

### 11.1 认证安全

- 密码使用 bcrypt 哈希存储，salt rounds >= 12
- JWT Token 有效期 24 小时，支持刷新
- 登录失败 5 次后锁定账号 15 分钟
- API Key 不存储在前端，通过后端代理调用

### 11.2 数据安全

- 简历数据加密存储（AES-256）
- 用户只能访问自己的简历数据
- 文件上传白名单校验（仅 JPG/PNG）
- 上传文件大小限制 10MB
- 生产环境强制 HTTPS

### 11.3 接口安全

- 所有 `/api/*` 接口（除 auth 外）需 JWT 认证
- 请求频率限制：每用户每分钟 30 次
- SQL 注入防护：使用 ORM 参数化查询
- XSS 防护：AI 输出 HTML 前进行消毒（sanitize）

---

## 十二、开发规范

### 12.1 代码风格

- Python：遵循 PEP 8，使用 type hints
- JavaScript：ES6+，camelCase 命名
- HTML：语义化标签，Tailwind CSS 原子类
- 文件命名：snake_case (Python)，camelCase (JS)

### 12.2 Git 提交规范

```
feat: 新功能
fix: 修复 Bug
docs: 文档更新
style: 代码格式调整
refactor: 重构
test: 测试相关
chore: 构建/工具链
```

### 12.3 分支策略

- `main`：生产分支
- `develop`：开发分支
- `feature/*`：功能分支
- `fix/*`：修复分支

---

## 十三、迭代规划

### Phase 1 - MVP（最小可用版本）

- [x] 前端页面框架（index.html）
- [x] FastAPI 后端搭建
- [x] 用户注册/登录（JWT 认证）
- [x] settings.json 配置读取
- [x] LLM API 调用封装（DashScope 兼容，模型 qwen3.7-max）
- [x] 基础简历优化（文本输入 → HTML 输出）
- [x] SQLite 数据库初始化
- [x] 结果展示 + PDF 导出（浏览器 print）
- [x] API 集成测试（229 个测试用例全部通过）

### Phase 2 - 核心功能

- [x] 简历历史管理（CRUD）
- [x] 版本追踪（同一简历多次优化）
- [x] 图片 OCR 识别（Qwen3.7-Max 多模态）
- [ ] AI 预检功能（右侧对话框，检查填写信息合理性）
- [ ] 对话微调功能（底部对话框，不额外消耗点数）
- [x] 点数系统（新用户赠送 3 点，每次优化消耗 1 点）
- [x] 充值功能（模拟支付，10/50/100 点三档）
- [x] 优化结果评分
- [x] 用户反馈收集
- [x] 知识库基础框架（手动管理）

### Phase 3 - 知识库与智能

- [x] 知识自动提取（每次优化后）
- [x] 知识库检索与注入（优化时参考历史知识）
- [x] JD 关键词自动积累
- [ ] 行业分类自动识别
- [ ] 知识效果评分（基于用户反馈）
- [x] 岗位搜索功能（从招聘平台获取 JD）

### Phase 4 - 体验升级

- [ ] 多简历模板支持
- [ ] 导出 PDF 原生支持
- [x] 导出 Word（.docx）
- [ ] 实时优化进度（SSE/WebSocket）
- [ ] 移动端适配优化
- [ ] 数据统计仪表盘
- [ ] 简历对比视图（优化前后对照）
- [ ] AI 面试模拟（高级功能）

---

## 十四、启动与部署

### 14.1 本地开发

```bash
# 安装依赖
pip install -r requirements.txt

# 初始化数据库
python -m backend.database init

# 启动后端
uvicorn backend.main:app --reload --port 8000

# 前端直接用浏览器打开
# frontend/index.html
```

### 14.2 requirements.txt

```
fastapi==0.115.0
uvicorn[standard]==0.34.0
sqlalchemy==2.0.36
alembic==1.14.0
python-jose[cryptography]==3.3.0
passlib[bcrypt]==1.7.4
python-multipart==0.0.17
httpx==0.28.0
pillow==11.0.0
pydantic==2.10.0
```

---

*文档版本：v1.0*
*最后更新：2026-06-01*
*驱动模型：qwen3.7-max（通过 DashScope）*
