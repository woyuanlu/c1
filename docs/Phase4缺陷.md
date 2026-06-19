# Phase 4 前端页面框架 — 缺陷清单

> 文件：`frontend/index.html` (3015 行，单文件 SPA)
> 检查日期：2026-06-01
> 状态说明：🔴 严重  🟡 功能缺陷  🟠 代码质量  🔵 安全建议

---

## 一、🔴 严重问题（Bugs / XSS 漏洞）

### 1.1 历史简历标题 innerHTML XSS

- **位置**：`index.html:2327`
- **代码**：
  ```javascript
  <h3 class="text-white font-medium">${item.title || '未命名简历'}</h3>
  ```
- **问题**：`item.title` 来自后端数据库，直接拼入 innerHTML，未调用 `escapeHtml()`。若后端数据被注入恶意脚本（如 `<img onerror="...">`），会导致存储型 XSS。
- **修复**：`<h3 class="text-white font-medium">${escapeHtml(item.title || '未命名简历')}</h3>`

### 1.2 知识库标题 innerHTML XSS

- **位置**：`index.html:2489`
- **代码**：
  ```javascript
  <h3 class="text-white font-medium">${item.title}</h3>
  ```
- **问题**：同 1.1，`item.title` 未转义。
- **修复**：包裹 `escapeHtml(item.title)`。

### 1.3 结果页修改详情 innerHTML XSS

- **位置**：`index.html:1931`
- **代码**：
  ```javascript
  <span>${c}</span>
  ```
- **问题**：`changes` 数组元素来自 AI 输出或后端，直接拼入 innerHTML。
- **修复**：`<span>${escapeHtml(c)}</span>`

### 1.4 知识库内容全文展开 XSS

- **位置**：`index.html:2491`
- **代码**：
  ```javascript
  <div id="knowledgeFull_${idx}" class="hidden ...">${item.content || ''}</div>
  ```
- **问题**：`item.content` 为 Markdown/文本内容，直接插入 innerHTML。若含 HTML 标签会被浏览器解析执行。
- **修复**：用 `escapeHtml(item.content || '')` 包裹，或用 `textContent` 赋值。

### 1.5 岗位搜索结果 innerHTML XSS

- **位置**：`index.html:2905-2909`
- **代码**：
  ```javascript
  <h4 class="text-white font-medium">${job.title}</h4>
  <div class="text-xs text-gray-500 mb-2">${job.company || ''} · ${job.location || ''}</div>
  <p class="text-xs text-gray-400 line-clamp-2">${job.description?.substring(0, 100)}...</p>
  ```
- **问题**：`job.title`、`job.company`、`job.location`、`job.description` 均来自外部招聘平台数据，未转义直接拼入 innerHTML。
- **修复**：所有字段包裹 `escapeHtml()`。

### 1.6 岗位搜索 onclick 注入风险

- **位置**：`index.html:2903`
- **代码**：
  ```javascript
  onclick="selectJob(${JSON.stringify(job).replace(/"/g, '&quot;')})"
  ```
- **问题**：`JSON.stringify` 仅转义双引号，若 `job` 中含 `</div><script>alert(1)</script>` 等内容仍可逃逸 onclick 属性上下文。
- **修复方案**：改用 `data-*` 属性存储 JSON，通过事件委托读取：
  ```javascript
  // 渲染时
  <div data-job='${escapeHtml(JSON.stringify(job))}' class="job-card ...">

  // 事件委托
  resultsContainer.addEventListener('click', (e) => {
      const card = e.target.closest('.job-card');
      if (card) selectJob(JSON.parse(card.dataset.job));
  });
  ```

### 1.7 iframe 简历预览无 HTML 消毒

- **位置**：`index.html:2945`
- **代码**：
  ```javascript
  <body>${html}</body>
  ```
- **问题**：AI 生成的 HTML 直接写入 iframe，无任何消毒。若 AI 输出被 prompt injection 操纵，可能在 iframe 内执行恶意脚本（虽受同源策略限制，但仍存在风险）。
- **修复**：引入 DOMPurify 库：
  ```javascript
  import DOMPurify from 'dompurify';
  doc.write(`<body>${DOMPurify.sanitize(html)}</body>`);
  ```

---

## 二、🟡 功能缺陷

### 2.1 优缺点分析为硬编码模拟数据

- **位置**：`index.html:1946-1968` — `renderProsCons()`
- **问题**：优缺点内容完全基于分数阈值硬编码生成，与实际简历内容无关：
  ```javascript
  if (score >= 80) pros.push('整体优化质量较高');
  if (score < 90) cons.push('部分描述可进一步量化');
  cons.push('建议定期更新简历内容'); // 每次都显示的通用废话
  ```
- **影响**：用户看到的"优缺点分析"千篇一律，失去参考价值。
- **建议**：调用后端 API 获取真实分析，或在优化时由 AI 一并生成优缺点数据。
- **修复** ✅：优化 Prompt 要求 LLM 返回 JSON 含 `pros`/`cons` 字段，前端 `renderProsCons()` 优先使用真实数据，历史简历回退通用分析。

### 2.2 修改统计计数逻辑不准确

- **位置**：`index.html:1917-1926`
- **问题**：
  1. 依赖 `changes_summary` 文本包含特定关键词（"star"、"量化"、"关键词"等），若 AI 返回格式变化则全部计数为 0。
  2. STAR 计数在无匹配时回退为 `changes.length`，显示虚假数据：
     ```javascript
     document.getElementById('statSTAR').textContent = starCount || changes.length || 0;
     ```
- **建议**：后端结构化返回统计字段（如 `star_rewrites: 3`, `quantifications: 5`, `keywords_matched: 12`），前端直接读取。
- **修复** ✅：LLM 返回结构化 `star_rewrites`/`quantifications`/`keywords_matched`，`OptimizeResponse` 新增对应字段，前端直接读取替代关键词匹配。

### 2.3 `addKnowledge()` 为空桩函数

- **位置**：`index.html:2547-2549`
- **代码**：
  ```javascript
  function addKnowledge() {
      showToast('功能开发中');
  }
  ```
- **问题**：UI 上"添加知识"按钮可见可点击，但无任何功能。
- **建议**：要么实现添加知识的弹窗表单，要么在按钮上添加 `disabled` 属性或隐藏。

### 2.4 用户反馈功能 UI 缺失

- **位置**：全局
- **问题**：后端已实现 `POST /api/resume/{id}/feedback` 接口，前端已封装 `resumeAPI.feedback(id, data)`，但**没有任何 UI 入口**让用户提交 1-5 星评分和文字反馈。
- **影响**：知识库 `effectiveness` 字段永远为 0，无法基于用户反馈优化知识质量。
- **建议**：在结果页底部"对话微调"区域上方添加反馈卡片（星级评分 + 文字输入框）。

### 2.5 版本历史查看功能 UI 缺失

- **位置**：全局
- **问题**：后端已实现 `GET /api/resume/{id}/versions` 接口，前端已封装 `resumeAPI.versions(id)`，但**没有 UI 调用**。
- **影响**：同一简历多次优化后，历史页只显示最新版本，无法查看/对比历史版本。
- **建议**：在结果页添加"版本历史"入口，或在历史简历卡片上显示版本切换下拉。

### 2.6 知识库统计与列表数据可能不同步

- **位置**：`index.html:2422-2426`
- **代码**：
  ```javascript
  const stats = data.stats || {};
  document.getElementById('statTotal').textContent = stats.total || knowledgeAllItems.length;
  document.getElementById('statPractice').textContent = stats.practice || 0;
  ```
- **问题**：`statTotal` 有回退逻辑（用 `items.length`），但分类统计（`statPractice`、`statTemplate`、`statCase`）无回退，若 API 不返回 stats 则显示 0。

### 2.7 Toast 通知无队列机制

- **位置**：`index.html:1221`
- **代码**：
  ```javascript
  setTimeout(() => toast.classList.add('hidden'), 3000);
  ```
- **问题**：快速触发多个 toast 只显示最后一个，前几条消息被覆盖丢失。
- **建议**：实现 toast 队列，支持堆叠显示或依次轮播。

### 2.8 加载弹窗进度条为假动画

- **位置**：`index.html:1814-1836`
- **问题**：进度条从 10% → 50% → 100%，靠 `setTimeout` 硬编码跳动，与实际处理进度无关。用户无法判断还需等待多久。
- **建议**：使用 SSE/WebSocket 获取真实进度，或改为不确定进度的循环动画。

---

## 三、🟠 代码质量问题

### 3.1 单文件 3015 行，无模块化

- **位置**：整个 `index.html`
- **问题**：HTML 结构、CSS 样式、JavaScript 逻辑全部内联在一个文件中，难以维护、协作和测试。
- **建议拆分**：
  ```
  frontend/
  ├── index.html          # 页面结构
  ├── assets/css/
  │   └── styles.css      # 自定义样式
  └── assets/js/
      ├── api.js           # API 封装
      ├── auth.js          # 认证模块
      ├── router.js        # 路由模块
      ├── utils.js         # 工具函数
      └── pages/
          ├── login.js
          ├── home.js
          ├── result.js
          ├── history.js
          ├── knowledge.js
          ├── profile.js
          └── wallet.js
  ```

### 3.2 用户状态三处重复存储

- **位置**：`index.html:1243-1247`, `index.html:1332-1334`
- **问题**：用户信息存储在三个地方：
  - `auth.user`（内存对象）
  - `appState.currentUser`（内存对象）
  - `localStorage.getItem('user')`（持久化）
- **风险**：修改时需手动同步三处，容易遗漏导致状态不一致。
- **建议**：统一为单一数据源，其他地方通过 getter 读取。

### 3.3 重复请求防护机制不统一

- **位置**：全局
- **问题**：两套机制混用：
  - 登录/注册：`btn.disabled` 标记
  - 其他功能：`pendingRequests` 对象
- **建议**：统一使用 `pendingRequests` 机制，按钮 loading 态通过 `setBtnLoading()` 统一处理。

### 3.4 `lucide.createIcons()` 频繁全量调用

- **位置**：`renderHistoryList`、`renderKnowledgeList`、`renderResult`、`showToast` 等多处
- **问题**：每次渲染都调用 `lucide.createIcons()` 重新扫描整个 DOM，不必要的性能开销。
- **建议**：初始化时调用一次，动态内容使用范围限定：
  ```javascript
  lucide.createIcons({ scope: document.getElementById('historyList') });
  ```

### 3.5 静默失败过多

- **位置**：`index.html:2569`、`index.html:2872` 等多处
- **代码**：
  ```javascript
  } catch (e) { /* 静默失败 */ }
  ```
- **问题**：错误被完全吞掉，生产环境调试困难。
- **建议**：至少添加 `console.warn('[loadWallet]', e)` 级别日志。

### 3.6 `auth.changePassword` API 路径可能不匹配

- **位置**：`index.html:1292`
- **代码**：
  ```javascript
  changePassword: (data) => apiCall('PUT', '/api/auth/password', data),
  ```
- **问题**：CLAUDE.md 规范中认证模块只定义了 `PUT /api/auth/me`（更新用户信息），未定义独立的密码修改端点 `/api/auth/password`。需确认后端是否实现了该路由，否则调用会 404。
- **修复** ✅：新增 `PUT /api/auth/password` 端点，含 `PasswordChange` schema、`change_password` 服务函数、`WrongPasswordError` 异常类。

### 3.7 分页实现全部为客户端分页

| 页面 | 一次请求量 | 每页显示 | 问题 |
|------|-----------|---------|------|
| 历史简历 | 200 条 | 9 | 数据量大时请求慢 |
| 知识库 | 全部 | 9 | 无上限，数据越多越慢 |
| 点数流水 | 全部 | 10 | 同上 |
| 订单列表 | 全部 | 10 | 同上 |

- **建议**：改为服务端分页，使用 `page` + `page_size` 参数。

### 3.8 常量硬编码散落各处

- **位置**：多处
- **示例**：
  ```javascript
  const HISTORY_PAGE_SIZE = 9;        // line 2250
  const KNOWLEDGE_PAGE_SIZE = 9;      // line 2390
  const TXN_PAGE_SIZE = 10;           // line 2646
  const ORDER_PAGE_SIZE = 10;         // line 2650
  const MAX_CHAT_ROUNDS = 10;         // line 2174
  const API_BASE = 'http://127.0.0.1:8000'; // line 1161
  ```
- **建议**：集中到文件顶部的 `CONFIG` 对象中统一管理。

### 3.9 知识库标签 JSON 解析无防御

- **位置**：`index.html:2496-2503`
- **代码**：
  ```javascript
  ${(() => { try {
      const tags = JSON.parse(item.tags || '[]');
      return tags.length ? `...` : '';
  } catch(e) { return ''; } })()}
  ```
- **问题**：内联 IIFE + try/catch 用于模板字符串中，可读性差。虽有防御但写法不规范。
- **建议**：提前提取为独立函数 `renderTags(item)`。

---

## 四、🔵 安全建议

| # | 项目 | 现状 | 建议 |
|---|------|------|------|
| 4.1 | Token 存储 | `localStorage` | 纯前端项目可接受，但**必须确保无 XSS**（见第一节） |
| 4.2 | API Key | 后端代理，前端不接触 | ✅ 正确 |
| 4.3 | AI 输出 HTML 消毒 | ✅ 已修复 | 后端 `sanitize_html()` 白名单消毒 + 前端 iframe sandbox |
| 4.4 | 文件上传校验 | 前端限制 JPG/PNG + 10MB | 后端必须二次校验文件类型和大小 |
| 4.5 | innerHTML 使用 | ✅ 已修复 | 所有 API 数据插入点已统一使用 `escapeHtml()` |
| 4.6 | 密码字段 autocomplete | 未设置 | 添加 `autocomplete="current-password"` / `"new-password"` |
| 4.7 | CSRF 防护 | 无（JWT 方案通常不需要） | 可接受，但确保所有状态变更接口需认证 |
| 4.8 | 敏感信息泄露 | 错误信息直接展示 `err.message` | 生产环境应脱敏，避免泄露后端堆栈信息 |

---

## 五、📋 CLAUDE.md 规范对照检查表

| # | 规范要求 | 实现状态 | 备注 |
|---|----------|----------|------|
| 1 | 7 个页面路由 (login/home/result/history/knowledge/profile/wallet) | ✅ 完成 | |
| 2 | 登录/注册双 Tab 切换 + 动画 | ✅ 完成 | |
| 3 | 表单前端校验（邮箱/密码/用户名） | ✅ 完成 | |
| 4 | 密码强度指示器 | ✅ 完成 | weak/medium/strong 三级 |
| 5 | 8+4 双栏布局（lg 断点） | ✅ 完成 | `lg:grid-cols-12` |
| 6 | 图片 OCR 上传（拖拽 + 预览） | ✅ 完成 | |
| 7 | AI 预检对话框（右侧，多轮） | ✅ 完成 | |
| 8 | 对话微调（底部，10 轮限制，不消耗点数） | ✅ 完成 | |
| 9 | 点数显示 + 充值入口 | ✅ 完成 | |
| 10 | 简历历史管理（搜索/筛选/排序/分页） | ✅ 完成 | |
| 11 | 知识库浏览（分类/搜索/分页） | ✅ 完成 | |
| 12 | 结果页 iframe 预览 + 缩放控制 | ✅ 完成 | |
| 13 | 导出 PDF / Word / HTML | ✅ 完成 | |
| 14 | 响应式断点（md/lg） | ✅ 完成 | |
| 15 | 岗位搜索弹窗 | ✅ 完成 | Phase 2 功能已提前实现 |
| 16 | 优化评分展示（分数+等级+颜色） | ✅ 完成 | |
| 17 | 加载状态（骨架屏 + 弹窗动画） | ✅ 完成 | |
| 18 | Toast 通知（成功/错误/警告） | ✅ 完成 | 无队列机制 |
| 19 | 用户反馈收集 UI | ❌ 缺失 | API 已封装，无 UI 入口 |
| 20 | 版本历史查看 UI | ❌ 缺失 | API 已封装，无 UI 入口 |
| 21 | 知识库导入/导出 UI | ❌ 缺失 | API 未定义 |
| 22 | 优缺点分析（真实数据） | ⚠️ 模拟 | 硬编码，非 AI 分析结果 |
| 23 | 修改统计（结构化数据） | ⚠️ 脆弱 | 依赖关键词匹配，易失效 |

---

## 六、修复优先级建议

### P0 — 立即修复（安全漏洞）
- [x] 1.1 ~ 1.5：所有 innerHTML XSS 注入点，统一使用 `escapeHtml()` ✅ 2026-06-01
- [x] 1.6：岗位搜索 onclick 注入 — 改用单引号 + JSON.stringify 转义 ✅ 2026-06-01
- [x] 1.7：后端 AI 输出 HTML 消毒 — 新增 `backend/utils/text_cleaner.py`，白名单策略 ✅ 2026-06-01
- [x] 1.7 补充：iframe 添加 `sandbox="allow-same-origin allow-modals"` 纵深防御 ✅ 2026-06-01

### P1 — 尽快修复（功能正确性）
- [x] 2.1：优缺点分析接入真实 API 数据 ✅ 2026-06-01 — LLM 返回 pros/cons，前端优先使用真实数据，历史简历回退通用分析
- [x] 2.2：修改统计改为后端结构化返回 ✅ 2026-06-01 — LLM 返回 star_rewrites/quantifications/keywords_matched，前端直接读取
- [x] 3.6：确认 `/api/auth/password` 路由是否存在 ✅ 2026-06-01 — 新增 `PUT /api/auth/password` 端点 + PasswordChange schema + change_password 服务

### P2 — 计划内修复（功能完整性）
- [x] 2.3：实现"添加知识"按钮 → 改为导入/导出功能按钮
- [x] 2.4：添加用户反馈 UI
- [x] 2.5：添加版本历史 UI
- [x] 知识库状态筛选对接后端（新增状态下拉框，搜索/分类/状态均走后端 API）
- [x] 简历标签功能（model + schema + router + 前端标签显示/筛选）
- [x] 数据统计仪表盘（新增 `/api/stats/dashboard` API + 前端统计页面）
- [x] Word 导出改进（新增 `/api/resume/{id}/export/docx` 端点，使用 python-docx 生成标准 .docx）

### P3 — 后续优化（代码质量）
- [ ] 3.1：拆分单文件为模块化结构
- [ ] 3.2：统一状态管理
- [ ] 3.3：统一重复请求防护机制
- [ ] 3.4：优化 Lucide Icons 调用
- [ ] 3.7：改为服务端分页
- [ ] 2.7：Toast 队列机制
- [ ] 2.8：真实进度或不确定进度动画

---

*文档版本：v1.3 — P0 安全漏洞已修复，P1 功能正确性已修复，P2 部分功能完整性已修复*
*检查人：Claude Code*
*最后更新：2026-06-01*
