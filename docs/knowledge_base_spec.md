# 知识库内容规范文档

> 本文档定义 AI 简历优化助手知识库的内容格式、质量标准与管理规则。
> 知识库是系统核心资产，每次简历优化都会自动积累新知识，持续提升优化质量。

---

## 一、知识库总体架构

```
knowledge_base/
├── industry_best_practices/       # 行业最佳实践（人工维护 + AI 辅助生成）
├── resume_templates/              # 简历模板库（人工维护）
├── optimization_cases/            # 优化案例库（每次优化自动积累）
└── jd_keywords/                   # JD 关键词库（每次优化自动积累）
```

### 1.1 四大知识分类

| 分类 | 英文标识 | 数据库 category 值 | 来源 | 更新频率 |
|------|---------|-------------------|------|---------|
| 行业最佳实践 | Industry Best Practices | `industry_practice` | 人工 + AI | 低频（按行业扩展） |
| 简历模板 | Resume Templates | `resume_template` | 人工维护 | 低频（季度更新） |
| 优化案例 | Optimization Cases | `optimization_case` | 自动积累 | 每次优化后 |
| JD 关键词 | JD Keywords | `jd_keyword` | 自动积累 | 每次优化后 |

### 1.2 知识条目数据库字段

每条知识在 `knowledge_entries` 表中存储，字段如下：

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `id` | INTEGER | 自增 | 主键 |
| `category` | VARCHAR(50) | ✅ | 分类标识：`industry_practice` / `resume_template` / `optimization_case` / `jd_keyword` |
| `title` | VARCHAR(200) | ✅ | 知识标题，简洁描述 |
| `content` | TEXT | ✅ | 知识正文（Markdown 格式） |
| `source` | VARCHAR(50) | ✅ | 来源：`system`（系统预置）/ `manual`（人工添加）/ `auto_extract`（AI 自动提取）。默认值：`system` |
| `resume_id` | INTEGER | 可选 | 关联的简历 ID（仅 `source` 为 `auto_extract` 时有值，否则为 NULL） |
| `industry` | VARCHAR(50) | 可选 | 行业标签，如 `互联网`、`金融`、`医疗` |
| `job_title` | VARCHAR(100) | 可选 | 岗位标签，如 `前端工程师`、`产品经理` |
| `tags` | TEXT | 可选 | JSON 数组，额外标签。标签命名规范：使用中文，2-4 个字，如 `["STAR原则", "量化数据", "应届生"]`。避免同义标签（统一用"前端"而非"前端开发"/"Frontend"） |
| `status` | VARCHAR(20) | 默认 `active` | 状态：`active`（正常使用）/ `review_needed`（待审核）/ `archived`（已归档） |
| `usage_count` | INTEGER | 默认 0 | 被优化任务引用的次数 |
| `effectiveness` | FLOAT | 默认 0.0 | 效果评分（0.0 - 1.0），基于用户反馈自动计算。初始值见 Section 6.1 |
| `created_at` | DATETIME | 自动 | 创建时间 |
| `updated_at` | DATETIME | 自动 | 最后更新时间 |

---

## 二、行业最佳实践（industry_best_practices）

### 2.1 文件命名规范

```
{行业英文}_resume_rules.md
```

**命名示例：**
- `tech_resume_rules.md` — 技术岗
- `finance_resume_rules.md` — 金融岗
- `marketing_resume_rules.md` — 市场岗
- `design_resume_rules.md` — 设计岗
- `healthcare_resume_rules.md` — 医疗岗
- `education_resume_rules.md` — 教育岗
- `manufacturing_resume_rules.md` — 制造业
- `general_resume_rules.md` — 通用规范（必选，兜底知识）

### 2.2 内容结构模板

每个行业最佳实践文件必须包含以下章节：

```markdown
# {行业名称}简历最佳实践

## 1. 行业概述
简要描述该行业对简历的核心关注点（2-3 句话）。

## 2. 通用规则
- 列出该行业简历的通用写作规则
- 每条规则简洁明确，1-2 句话
- 数量要求：不少于 8 条，建议 10-15 条（过少覆盖不足，过多则重点不突出）

## 3. 高频关键词
列出该行业 JD 中出现频率最高的关键词，按重要性排序。
每行一个关键词，附带同义词/变体。

## 4. 量化数据模板
提供该行业常用的量化描述模板，可直接套用：
- "优化了 XX，使 YY 提升了 ZZ%"
- 每个模板附带 2-3 个真实示例

## 5. STAR 案例
提供 2-3 个该行业的 STAR 原则优秀案例：
- Situation: 背景描述
- Task: 任务目标
- Action: 具体行动
- Result: 量化结果

## 6. 常见错误
列出该行业简历中最常犯的错误，以及修正建议。

## 7. 职级差异
说明初级/中级/高级/管理层简历在该行业中的差异化策略。
```

### 2.3 内容质量标准

| 维度 | 要求 |
|------|------|
| 准确性 | 所有规则和关键词必须基于真实行业现状，定期更新 |
| 可操作性 | 每条规则必须可直接指导简历修改，避免空泛描述 |
| 量化优先 | 量化数据模板必须包含具体数字范围，而非模糊描述 |
| 覆盖面 | 通用规则不少于 8 条，关键词不少于 20 个 |
| 示例充分 | STAR 案例不少于 2 个，覆盖不同职级 |

### 2.4 示例：技术岗最佳实践（节选）

```markdown
# 技术岗简历最佳实践

## 1. 行业概述
技术岗简历的核心是证明技术能力与项目经验。招聘方关注技术栈匹配度、
系统设计能力、问题解决能力以及技术影响力。

## 2. 通用规则
- 使用 STAR 原则描述项目经历，突出技术决策和量化成果
- 量化技术成果：性能提升百分比、用户规模、代码覆盖率、可用性指标
- 突出技术栈与 JD 的匹配度，将匹配技术放在技能模块前列
- 避免使用"精通"除非有充分佐证（开源项目、技术博客、专利）
- 技术名词保持原始大小写：JavaScript（非 javascript）、React（非 react）
- 开源贡献和技术博客可单独列出，体现技术影响力
- 系统设计经历需说明规模：QPS、数据量、并发数、可用性 SLA

## 3. 高频关键词
- React / React.js / ReactJS
- TypeScript / TS
- Vue / Vue.js / Vue3
- Node.js / Node
- 微服务 / Microservices
- 性能优化 / Performance Optimization
- CI/CD / 持续集成
- Docker / Kubernetes / K8s
- 分布式系统 / Distributed Systems
- 数据库优化 / SQL调优

## 4. 量化数据模板
- "优化接口响应时间从 {原耗时}ms 降至 {新耗时}ms，提升 {百分比}%"
- "主导重构 {模块名}，代码量减少 {百分比}%，测试覆盖率从 {原}% 提升至 {新}%"
- "负责日均 {数量} 万 PV 的系统架构设计与维护"
- "引入 {技术方案}，构建效率提升 {百分比}%，部署频率从 {原频率} 提升至 {新频率}"
```

---

## 三、简历模板库（resume_templates）

### 3.1 文件命名规范

```
{模板类型英文}.md
```

**命名示例：**
- `ats_friendly_template.md` — ATS 友好通用模板
- `senior_engineer_template.md` — 高级工程师模板
- `fresh_graduate_template.md` — 应届生模板
- `career_switch_template.md` — 转行模板
- `product_manager_template.md` — 产品经理模板
- `freelancer_template.md` — 自由职业者模板

### 3.2 内容结构模板

```markdown
# {模板名称}

## 适用场景
描述该模板适用的人群和场景。

## 模板结构
列出简历的模块顺序和每个模块的必要性。

## HTML 模板
完整的 HTML 模板代码，包含：
- 语义化标签（h1/h2/h3/p/ul/li）
- 内联样式（白底黑字，A4 打印友好）
- 占位符文本（用 {占位符名称} 标注）

## 使用说明
- 如何填写每个模块
- 哪些信息必须填写，哪些可选
- 排版注意事项
```

### 3.3 HTML 模板质量标准

| 维度 | 要求 |
|------|------|
| 语义化 | 必须使用 `h1`-`h3`、`p`、`ul/li`、`section` 等语义标签 |
| 打印友好 | 白底黑字（`color: #000; background: #fff`），字号 10-12pt，行距 1.4-1.6，A4 纸面适配（`max-width: 210mm`，页边距 15-20mm） |
| ATS 兼容 | 不使用表格布局、图片、图标字体；纯文本可读 |
| 无外部依赖 | 不引用 CSS 框架、字体 CDN、JavaScript |
| 内联样式 | 所有样式使用 `style` 属性，不依赖外部 CSS |
| 占位符 | 所有待填项用 `{名称}` 标注，如 `{姓名}`、`{手机号}` |

### 3.4 示例：ATS 友好模板结构

```html
<div style="font-family: 'Helvetica Neue', Arial, 'PingFang SC', 'Microsoft YaHei', sans-serif; max-width: 210mm; margin: 0 auto; padding: 20mm; color: #000; background: #fff;">
  <!-- 个人信息 -->
  <header style="text-align: center; margin-bottom: 20px;">
    <h1 style="font-size: 24px; margin-bottom: 8px;">{姓名}</h1>
    <p>{手机号} | {邮箱} | {所在城市}</p>
    <p>求职意向：{目标岗位}</p>
  </header>

  <!-- 教育背景 -->
  <section>
    <h2 style="font-size: 16px; border-bottom: 1px solid #333; padding-bottom: 4px;">教育背景</h2>
    <div>
      <strong>{学校名称}</strong> — {专业}（{学历}）
      <span style="float: right;">{入学年份} - {毕业年份}</span>
      <p>{GPA/排名/主修课程（可选）}</p>
    </div>
  </section>

  <!-- 工作经历 -->
  <section>
    <h2 style="font-size: 16px; border-bottom: 1px solid #333; padding-bottom: 4px;">工作经历</h2>
    <!-- 每段工作经历使用 STAR 格式 -->
    <div>
      <strong>{公司名称}</strong> — {职位}
      <span style="float: right;">{入职时间} - {离职时间}</span>
      <ul>
        <li><strong>S:</strong> {背景描述}</li>
        <li><strong>T:</strong> {任务目标}</li>
        <li><strong>A:</strong> {具体行动}</li>
        <li><strong>R:</strong> {量化结果}</li>
      </ul>
    </div>
  </section>

  <!-- 技能清单 -->
  <section>
    <h2 style="font-size: 16px; border-bottom: 1px solid #333; padding-bottom: 4px;">技能清单</h2>
    <p><strong>编程语言：</strong>{技能1}、{技能2}、{技能3}</p>
    <p><strong>框架工具：</strong>{框架1}、{框架2}、{框架3}</p>
    <p><strong>其他技能：</strong>{技能A}、{技能B}</p>
  </section>
</div>
```

---

## 四、优化案例库（optimization_cases）

### 4.1 自动生成机制

每次简历优化完成后，系统自动执行以下流程：

```
用户提交简历 + JD
       │
       ▼
  AI 完成优化 ──────────────────────┐
       │                           │
       ▼                           ▼
  返回优化结果给用户          知识提取 Prompt
       │                           │
       ▼                           ▼
  用户评分反馈（1-5星）       AI 提取优化知识点
       │                           │
       ▼                     ┌─────┴─────┐
  更新 effectiveness         │ 提取成功？ │
                             └─────┬─────┘
                            是 ╱       ╲ 否
                             ╱           ╲
                   存入 knowledge_entries   记录失败日志
                   + 生成案例文件           不阻断主流程
```

### 4.2 文件命名规范

```
case_{序号}_{行业英文}_{岗位英文}.md
```

**命名示例：**
- `case_001_tech_frontend_senior.md`
- `case_002_finance_analyst.md`
- `case_003_tech_backend_mid.md`
- `case_004_marketing_manager.md`

序号从 `001` 开始，三位数字，全局递增（不按行业分段）。

**序号生成规则：**
1. 查询 `optimization_cases/` 目录下已有文件的最大序号
2. 新序号 = 最大序号 + 1，三位数字补零（如 `001`、`002`、...、`999`）
3. 超过 999 时扩展为四位数字（`1000`、`1001`...）
4. 同时在 `knowledge_entries` 表中记录对应的 `id`，用于反向关联

### 4.3 内容结构模板

```markdown
# 优化案例 #{序号}

## 基本信息
- **行业：** {行业}
- **岗位：** {岗位名称}
- **职级：** {初级/中级/高级/管理层}
- **来源简历ID：** {resume_id}
- **创建时间：** {YYYY-MM-DD HH:MM}
- **用户评分：** {1-5 星，未评分时为"待评"}

## 优化前摘要
原始简历的核心内容摘要（脱敏处理，去除个人隐私信息）。
控制在 200 字以内。

## 优化后摘要
优化后简历的核心改进摘要。控制在 200 字以内。

## 提取的优化模式

### 模式 1：{模式类型}
- **类型：** {quantification / star_rewrite / keyword_match / structure}
- **标题：** {简短标题}
- **描述：** {优化手法的详细描述}
- **优化前：** > "{原始表述}"
- **优化后：** > "{优化后表述}"
- **标签：** {标签1}, {标签2}

### 模式 2：...
（以此类推）

## JD 关键词
从该案例 JD 中提取的高频关键词：
{关键词1}, {关键词2}, {关键词3}, ...

## 经验总结
从该案例中提炼的通用优化经验（2-3 条）。
```

### 4.4 自动提取的优化模式类型

| 类型标识 | 名称 | 说明 | 示例 |
|---------|------|------|------|
| `quantification` | 量化数据 | 将模糊描述转化为量化数据 | "负责用户系统" → "负责日均 500 万用户的认证系统" |
| `star_rewrite` | STAR 重写 | 使用 STAR 原则重写经历描述 | 流水账式描述 → 结构化 STAR 描述 |
| `keyword_match` | 关键词匹配 | 将 JD 关键词自然融入简历 | JD 要求"微服务"→ 简历补充微服务架构经验 |
| `structure` | 结构优化 | 调整简历结构和模块顺序 | 将技能模块前置，匹配 JD 优先级 |

### 4.5 脱敏规则

自动提取案例时，必须对原始信息进行脱敏处理：

| 信息类型 | 处理方式 |
|---------|---------|
| 姓名 | 替换为 `{姓名}` |
| 手机号 | 替换为 `{手机号}` |
| 邮箱 | 替换为 `{邮箱}` |
| 身份证号 | 完全删除 |
| 具体公司名 | 替换为行业通用描述，如 `{某互联网公司}` |
| 具体地址 | 替换为 `{城市}` |
| 薪资信息 | 替换为区间描述：`15K-20K` → `{薪资范围}`，`年薪30万` → `{年薪范围}`。脱敏规则：去除所有具体数字，用占位符替代 |

---

## 五、JD 关键词库（jd_keywords）

### 5.1 自动生成机制

每次简历优化时，AI 从用户提供的 JD 中提取关键词，自动归类存入关键词库。
同一关键词多次出现时，`count` 累加，`weight` 按 Section 5.5 的公式重新计算。

### 5.2 文件命名规范

按岗位类别建立 JSON 文件：

```
{岗位类别英文}_keywords.json
```

**命名示例：**
- `frontend_keywords.json` — 前端
- `backend_keywords.json` — 后端
- `product_keywords.json` — 产品经理
- `data_keywords.json` — 数据分析/数据科学
- `design_keywords.json` — 设计
- `marketing_keywords.json` — 市场运营
- `finance_keywords.json` — 金融
- `general_keywords.json` — 通用关键词（跨行业）

### 5.3 JSON 数据结构

```json
{
  "category": "frontend",
  "category_cn": "前端开发",
  "last_updated": "2026-05-28T10:00:00Z",
  "total_keywords": 45,
  "keywords": [
    {
      "term": "React",
      "weight": 0.92,
      "aliases": ["React.js", "ReactJS", "react"],
      "category": "framework",
      "count": 128,
      "last_seen": "2026-05-28T10:00:00Z"
    },
    {
      "term": "TypeScript",
      "weight": 0.88,
      "aliases": ["TS", "typescript"],
      "category": "language",
      "count": 115,
      "last_seen": "2026-05-27T15:30:00Z"
    },
    {
      "term": "性能优化",
      "weight": 0.85,
      "aliases": ["Performance", "首屏加载", "Lighthouse", "Web Vitals"],
      "category": "skill",
      "count": 98,
      "last_seen": "2026-05-28T09:00:00Z"
    },
    {
      "term": "组件化",
      "weight": 0.78,
      "aliases": ["Component", "模块化", "组件封装"],
      "category": "concept",
      "count": 76,
      "last_seen": "2026-05-26T11:00:00Z"
    }
  ]
}
```

### 5.4 字段说明

| 字段 | 类型 | 说明 |
|------|------|------|
| `term` | string | 关键词标准形式 |
| `weight` | float | 权重（0.0 - 1.0），基于出现频率和 JD 重要性计算 |
| `aliases` | string[] | 同义词/变体列表，匹配时使用 |
| `category` | string | 关键词分类：`language` / `framework` / `tool` / `skill` / `concept` / `soft_skill` |
| `count` | integer | 累计在 JD 中出现的次数 |
| `last_seen` | string | 最后一次出现的时间（ISO 8601） |

### 5.5 权重计算规则

关键词权重由以下因素决定：

```
weight = base_frequency_score × 0.6 + jd_importance_score × 0.4
```

| 因素 | 说明 | 计算方式 |
|------|------|---------|
| `base_frequency_score` | 在历史 JD 中的出现频率 | `min(count / 100, 1.0)`，count 为该关键词累计出现次数 |
| `jd_importance_score` | 在单个 JD 中的重要性 | 按出现位置分档：出现在岗位标题中 = 1.0，出现在"必须/必备要求"段 = 0.9，出现在"优先/加分条件"段 = 0.6，出现在其他位置 = 0.3。多次出现取最高分。 |

权重更新时机：每次新 JD 关键词入库时，重新计算该关键词的 `weight` 值。
同时引入时间衰减：若 `last_seen` 超过 180 天，`weight` 自动乘以衰减系数 0.9（每 180 天衰减一次），防止过时关键词权重虚高。

### 5.6 关键词分类体系

| 分类标识 | 说明 | 示例 |
|---------|------|------|
| `language` | 编程语言 | Python, Java, JavaScript, Go |
| `framework` | 框架/库 | React, Vue, Spring Boot, Django |
| `tool` | 工具/平台 | Docker, Kubernetes, AWS, Jenkins |
| `skill` | 技能/能力 | 性能优化, 系统设计, 数据分析 |
| `concept` | 概念/方法论 | 微服务, 敏捷开发, CI/CD, TDD |
| `soft_skill` | 软技能 | 沟通能力, 团队协作, 项目管理 |
| `certification` | 证书/资质 | PMP, AWS认证, CPA |
| `industry` | 行业知识 | 金融科技, 电商, SaaS |

---

## 六、知识质量评估体系

### 6.1 效果评分（effectiveness）

知识条目的 `effectiveness` 字段（0.0 - 1.0）反映该知识对优化效果的贡献度。

**初始值：**
- 系统预置知识（`source = 'system'`）：初始值 `0.5`（中性起点）
- 人工添加知识（`source = 'manual'`）：初始值 `0.5`
- AI 自动提取知识（`source = 'auto_extract'`）：初始值 `0.3`（需更多验证）

**评分计算公式（指数移动平均）：**

```
new_effectiveness = old_effectiveness × 0.7 + feedback_score × 0.3
```

**数据来源：** 当用户对某次优化提交评分（`user_feedback` 表的 `rating` 字段）时，系统找出该次优化使用的所有知识条目（通过 `resume_id` 关联），用该评分更新这些知识条目的 `effectiveness`。

`feedback_score` 基于用户评分（`user_feedback.rating`）的映射：

| 用户评分（1-5星） | feedback_score |
|------------------|---------------|
| 5 星 | 1.0 |
| 4 星 | 0.8 |
| 3 星 | 0.5 |
| 2 星 | 0.2 |
| 1 星 | 0.0 |

**计算示例：** 某知识条目当前 `effectiveness = 0.5`，用户给出 4 星评分（`feedback_score = 0.8`）：
`new_effectiveness = 0.5 × 0.7 + 0.8 × 0.3 = 0.35 + 0.24 = 0.59`

### 6.2 知识淘汰规则

满足以下条件的知识条目将被标记为待审核：

| 条件 | 阈值 | 自动处理 |
|------|------|---------|
| 效果评分过低 | `effectiveness < 0.2` 且 `usage_count > 10` | 设置 `status = 'review_needed'`，从优化 Prompt 注入中排除 |
| 长期未使用 | `usage_count = 0` 且超过 90 天未更新 | 设置 `status = 'archived'`，不再参与知识注入 |
| 信息过时 | 需人工判断 | 人工审核后更新或删除 |

**执行流程：**

1. **自动检测**：系统每日定时任务扫描 `knowledge_entries` 表，检查上述条件
2. **标记状态**：满足条件的条目设置对应状态（需在 `knowledge_entries` 表中新增 `status` 字段，值为 `active` / `review_needed` / `archived`，默认 `active`）
3. **人工审核**：管理员在知识库管理页面查看待审核列表
4. **审核操作**：
   - 确认删除：物理删除条目
   - 修正后恢复：修改内容，设置 `status = 'active'`，重置 `effectiveness = 0.5`
   - 确认归档：保持 `archived` 状态，不再使用

> **注意**：需在 `knowledge_entries` 表中新增 `status VARCHAR(20) DEFAULT 'active'` 字段，用于支持淘汰机制。参见 CLAUDE.md 数据库设计中的对应更新。

### 6.3 知识去重规则

新知识入库前，需检查是否与已有知识重复。相似度计算推荐使用以下方法：

| 检查维度 | 算法 | 阈值 | 处理方式 |
|---------|------|------|---------|
| 标题相似度 | 编辑距离（Levenshtein）归一化，或 TF-IDF 余弦相似度 | > 0.8 | 合并到已有条目，更新内容 |
| 内容相似度 | TF-IDF 向量化 + 余弦相似度 | > 0.7 | 保留质量更高的版本（比较 `effectiveness` 和 `usage_count`） |
| 优化模式匹配 | 比对 `type` + `tags` 字段 | 完全匹配 | 合并标签和示例，保留更详细的版本 |

**去重流程：**
1. 提取新知识的标题和内容
2. 与同 `category` 下的已有条目逐一比对
3. 若命中去重规则，执行合并/替换操作，更新 `updated_at`
4. 若未命中，作为新条目插入

**质量判断标准（决定保留哪个版本）：**
- `effectiveness` 更高者优先
- `usage_count` 更大者优先
- `content` 字段更长（更详细）者优先

---

## 七、知识注入规则

### 7.1 注入时机

在简历优化 Prompt 中，系统会自动检索并注入相关知识：

```
优化任务开始
     │
     ▼
解析 JD → 提取行业/岗位/关键词
     │
     ▼
检索匹配知识：
  1. industry_best_practices/{行业}_resume_rules.md
  2. resume_templates/ 匹配模板
  3. optimization_cases/ 同行业/岗位案例（按 effectiveness 排序，取 Top 5）
  4. jd_keywords/ 匹配关键词
     │
     ▼
拼装为 {knowledge_context} 注入 Prompt
```

### 7.2 注入优先级与 Token 限制

**Token 预算：** 知识注入部分的总 Token 上限为 **3000 tokens**（约占 8192 max_tokens 的 37%，为主提示词和用户简历留足空间）。

当知识量超出 Token 预算时，按以下优先级裁剪：

| 优先级 | 知识类型 | Token 预算上限 | 裁剪策略 |
|-------|---------|--------------|---------|
| 1（最高） | 行业最佳实践 | 1200 tokens | 截断"常见错误"和"职级差异"章节，保留通用规则和量化模板 |
| 2 | JD 关键词 | 600 tokens | 按 weight 降序排列，超出部分截断 |
| 3 | 高分优化案例 | 800 tokens | 按 effectiveness 降序取 Top 3，超出部分截断 |
| 4（最低） | 简历模板 | 400 tokens | 仅保留模块结构清单，不注入完整 HTML 模板 |

**裁剪顺序：** 从优先级 4 开始依次裁剪，直到总 Token 数 ≤ 3000。若裁剪到优先级 1 仍超出，则对优先级 1 内容进行摘要压缩。

### 7.3 注入格式

注入到 Prompt 中的知识统一使用以下格式：

```markdown
## 参考知识库

### 行业最佳实践
{industry_best_practice_content}

### 匹配的 JD 关键词
{keyword1}（权重: 0.92）、{keyword2}（权重: 0.88）、{keyword3}（权重: 0.85）...

### 历史优化案例参考
**案例 1：{案例标题}**
- 行业/岗位：{行业} / {岗位}（{职级}）
- 优化模式：{模式类型} — {模式描述}
- 优化前：> "{原始表述}"
- 优化后：> "{优化后表述}"
- 经验要点：{1-2 句话总结}

**案例 2：...**
```

---

## 八、手动管理接口

### 8.1 支持的操作

| 操作 | API | 说明 |
|------|-----|------|
| 知识列表 | `GET /api/knowledge/list` | 分页 + 筛选查询知识条目 |
| 知识详情 | `GET /api/knowledge/{id}` | 获取单条知识详情 |
| 添加知识 | `POST /api/knowledge` | 手动添加新知识条目 |
| 编辑知识 | `PUT /api/knowledge/{id}` | 修改已有知识内容 |
| 删除知识 | `DELETE /api/knowledge/{id}` | 删除无效知识 |
| 知识统计 | `GET /api/knowledge/stats` | 知识库统计数据（各分类条数、平均 effectiveness 等） |
| 批量导入 | `POST /api/knowledge/import` | 批量导入 Markdown/JSON 文件（扩展功能） |
| 导出知识 | `GET /api/knowledge/export` | 导出全部知识为压缩包（扩展功能） |

> **注意：** 批量导入和导出为扩展功能，需同步更新 CLAUDE.md 的 API 规范。

### 8.2 手动添加请求体

```json
{
  "category": "industry_practice",
  "title": "技术岗简历量化数据指南",
  "content": "## 核心原则\n量化数据是技术岗简历...",
  "industry": "互联网",
  "job_title": "前端工程师",
  "tags": ["量化数据", "STAR原则", "技术岗"]
}
```

### 8.3 批量导入格式

支持两种导入格式：

**Markdown 文件：** 直接导入到对应分类目录，文件名即为命名规范。

**JSON 文件（关键词库）：**
```json
{
  "category": "frontend",
  "keywords": [
    {"term": "React", "weight": 0.5, "aliases": ["React.js"], "category": "framework"},
    {"term": "Vue", "weight": 0.5, "aliases": ["Vue.js", "Vue3"], "category": "framework"}
  ]
}
```

> **注意：** `weight` 为可选字段，缺省时默认值为 `0.5`。导入后系统会根据后续 JD 数据自动调整权重。

---

## 九、知识库初始化清单

系统首次部署时，需要预置以下知识文件：

### 9.1 必选文件（MVP 阶段）

| 文件 | 分类 | 优先级 |
|------|------|-------|
| `industry_best_practices/general_resume_rules.md` | 行业最佳实践 | P0 |
| `industry_best_practices/tech_resume_rules.md` | 行业最佳实践 | P0 |
| `resume_templates/ats_friendly_template.md` | 简历模板 | P0 |
| `resume_templates/fresh_graduate_template.md` | 简历模板 | P1 |
| `jd_keywords/frontend_keywords.json` | JD 关键词 | P1 |
| `jd_keywords/backend_keywords.json` | JD 关键词 | P1 |
| `jd_keywords/general_keywords.json` | JD 关键词 | P0 |

### 9.2 扩展文件（Phase 3+）

| 文件 | 分类 | 优先级 |
|------|------|-------|
| `industry_best_practices/finance_resume_rules.md` | 行业最佳实践 | P2 |
| `industry_best_practices/marketing_resume_rules.md` | 行业最佳实践 | P2 |
| `industry_best_practices/design_resume_rules.md` | 行业最佳实践 | P2 |
| `industry_best_practices/healthcare_resume_rules.md` | 行业最佳实践 | P3 |
| `industry_best_practices/education_resume_rules.md` | 行业最佳实践 | P3 |
| `resume_templates/senior_engineer_template.md` | 简历模板 | P2 |
| `resume_templates/career_switch_template.md` | 简历模板 | P2 |
| `resume_templates/product_manager_template.md` | 简历模板 | P2 |
| `resume_templates/freelancer_template.md` | 简历模板 | P3 |
| `jd_keywords/product_keywords.json` | JD 关键词 | P2 |
| `jd_keywords/data_keywords.json` | JD 关键词 | P2 |
| `jd_keywords/design_keywords.json` | JD 关键词 | P2 |
| `jd_keywords/marketing_keywords.json` | JD 关键词 | P3 |
| `jd_keywords/finance_keywords.json` | JD 关键词 | P3 |

---

## 十、版本与变更记录

### v1.0 — 2026-05-28

- 初始版本，定义四大知识分类与内容规范

### v1.1 — 2026-05-30

修正 19 项缺陷，具体如下：

**字段与结构：**
1. 补充 `status` 字段定义（`active` / `review_needed` / `archived`）
2. 补充案例序号生成规则（三位数字补零，全局递增）
3. 补充标签命名规范（中文，2-4 字，避免同义标签）

**效果评分体系：**
4. 完善 effectiveness 初始值（system=0.5, manual=0.5, auto_extract=0.3）
5. 补充 effectiveness 计算示例（指数移动平均公式）
6. 修正 weight "取平均值"的矛盾描述（改为加权公式）

**权重计算：**
7. 明确 `jd_importance_score` 的分档规则（标题=1.0, 必须=0.9, 优先=0.6, 其他=0.3）
8. 补充时间衰减机制（180 天未见，weight × 0.9）

**知识管理：**
9. 细化去重算法（Levenshtein 编辑距离 / TF-IDF 余弦相似度）
10. 完善知识淘汰执行流程（自动检测 → 标记 → 人工审核）
11. 增加 AI 提取失败处理分支（记录失败日志，不阻断主流程）

**Prompt 注入：**
12. 明确 Token 裁剪预算（总计 3000 tokens，按优先级分配）

**模板规范：**
13. 修正 HTML 模板字体栈（补充 PingFang SC、Microsoft YaHei）
14. 修正 HTML 模板颜色规范（`color: #000; background: #fff`）

**脱敏规则：**
15. 补充薪资脱敏示例（具体数字 → `{薪资范围}` 占位符）

**API 对齐：**
16. 统一 API 列表与 CLAUDE.md 对齐
17. 补充批量导入/导出 API 说明

**初始化清单：**
18. 补充初始化清单遗漏项（general_keywords.json 等）
19. 细化初始化清单优先级（P0/P1/P2/P3）

---

*文档版本：v1.1*
*最后更新：2026-05-30*
*关联文档：[CLAUDE.md](../CLAUDE.md) · [功能性需求分析.md](功能性需求分析.md)*
