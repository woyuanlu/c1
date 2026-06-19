# 知识库流程联调 Bug 报告

> 检查日期：2026-06-02
> 检查范围：知识自动提取、知识库查询、筛选搜索、CRUD 操作、知识注入优化
> 状态：🔴 待修复 1 / 🟡 待修复 2 / ✅ 已修复 1

---

## BUG-1：`optimize.py` 前向引用错误（严重）✅ 已修复

- **文件**：`backend/routers/optimize.py:67`
- **严重程度**：🔴 严重（阻断性）
- **影响范围**：`/api/optimize/check`（AI 预检）端点，以及整个优化路由模块的加载
- **复现步骤**：
  1. 启动 FastAPI 服务
  2. 服务启动时 import `backend.routers.optimize` 模块
  3. Python 解析 `CheckRequest` 类时，第 67 行 `list[ChatMessage]` 立即求值
  4. `ChatMessage` 在第 76 行才定义，抛出 `NameError: name 'ChatMessage' is not defined`
- **预期行为**：模块正常加载，`/api/optimize/check` 端点可用
- **实际行为**：模块加载失败，所有 `/api/optimize/*` 端点不可用
- **修复方案**：将 `ChatMessage` 类定义移到 `CheckRequest` 之前
- **修复状态**：✅ 已修复（2026-06-02），模块导入验证通过

---

## BUG-2：知识提取 `job_level` 存入 `job_title` 字段（中等）

- **文件**：`backend/services/optimize_service.py:151`
- **严重程度**：🟡 中等（数据语义错误）
- **影响范围**：自动提取的知识条目的 `job_title` 字段内容错误
- **复现步骤**：
  1. 提交简历进行优化
  2. 优化完成后自动提取知识点
  3. 查看 `knowledge_entries` 表中 `source="auto_extract"` 的条目
  4. `job_title` 字段存储的是 `"junior|mid|senior|lead"` 级别值，而非实际岗位名称
- **预期行为**：`job_title` 存储岗位名称（如"前端工程师"），`job_level` 单独存储
- **实际行为**：LLM 返回的 `job_level`（如 `"mid"`）被直接存入 `job_title` 字段
- **修复方案**：
  1. `knowledge_entries` 表新增 `job_level` 字段（或复用 `tags` 字段存储）
  2. 修正 `_extract_and_save_knowledge` 中的字段映射
  3. LLM 返回的 `job_level` 存入合适的位置

---

## BUG-3：评分 prompt 显示 `"None/5"`（中等）

- **文件**：`backend/services/llm_service.py:579`
- **严重程度**：🟡 中等（影响 LLM 输出质量）
- **影响范围**：知识提取的 LLM 调用
- **复现步骤**：
  1. 提交简历进行优化（不传评分参数）
  2. 优化完成后调用 `_extract_and_save_knowledge`
  3. `extract_knowledge()` 未接收 `rating` 参数，默认为 `None`
  4. `_build_knowledge_prompt` 中 `{rating}/5` 渲染为 `"None/5"`
- **预期行为**：评分未提供时显示"暂无评分"或省略该段
- **实际行为**：prompt 中显示 `"None/5"`，可能误导 LLM
- **修复方案**：在 `_build_knowledge_prompt` 中处理 `rating=None` 的情况

---

## 已验证通过的功能

| 功能 | 状态 | 说明 |
|------|------|------|
| 知识自动提取触发 | ✅ 正常 | `optimize()` 第 6 步正确调用 `_extract_and_save_knowledge()` |
| 知识库列表查询 | ✅ 正常 | `list_entries()` 支持四维筛选 + 分页 |
| 关键词搜索 | ✅ 正常 | `ILIKE` 模糊搜索标题和内容 |
| CRUD 操作 | ✅ 正常 | 创建/读取/更新/删除逻辑完整 |
| tags 序列化 | ✅ 正常 | JSON 字符串 ↔ Python 列表双向转换正确 |
| 知识注入 prompt | ✅ 正常 | 按 `effectiveness`/`usage_count` 排序取 top-N |
| 状态过滤 | ✅ 正常 | 自动提取的 `review_needed` 不参与优化 |
| 事务一致性 | ✅ 正常 | 知识提取在同一事务中，失败回滚 |
| 批量导入/导出 | ✅ 正常 | JSON 文件导入 + ZIP 导出功能完整 |
| 统计信息 | ✅ 正常 | 按分类/状态二维聚合 + 使用排行 |
