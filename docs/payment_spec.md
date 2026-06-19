# 支付系统设计文档

> 本文档定义 AI 简历优化助手的支付与点数体系设计。
> 当前阶段仅做功能预留，不对接真实支付接口。
> 功能预设详见 [yvshe.md](yvshe.md)，两份文档需保持一致。

---

## 一、设计目标

为系统提供商业化能力，通过按次付费的点数模式实现收入。用户充值获得点数，每次优化消耗点数，简单直观。

**核心原则：** 每次简历优化消耗 **1 点数**，不区分模型、不区分功能复杂度。

---

## 二、点数规则

### 2.1 点数获取

| 方式 | 点数 | 有效期 | 说明 |
|------|------|--------|------|
| 新用户赠送 | 3 点 | 90 天 | 注册即送，体验额度 |
| 充值购买 | 按套餐 | 永久 | 不过期 |
| 活动赠送 | 不定 | 30 天 | 运营活动发放 |

### 2.2 点数消耗

| 功能 | 消耗 | 说明 |
|------|------|------|
| 简历优化（首次生成） | 1 点 | 上传简历 → AI 优化 → 输出 HTML |
| 对话微调 | 0 点 | 首次生成后 24 小时内，最多 10 轮 |
| 重新优化 | 1 点 | 历史记录中重新生成，消耗新点数 |
| AI 预检 | 0 点 | 优化前的信息合理性检查 |
| 导出 PDF/Word/HTML | 0 点 | 结果导出免费 |

### 2.3 异常处理

| 场景 | 处理 |
|------|------|
| AI 生成超时 | 不扣除点数 |
| AI 生成失败 | 退回已扣除点数 |
| 网络中断 | 不扣除点数 |

---

## 三、充值套餐

| 套餐 | 点数 | 价格 | 单价 | 备注 |
|------|------|------|------|------|
| 体验包 | 10 点 | ¥9.9 | ¥0.99/点 | 适合偶尔使用 |
| 标准包 | 50 点 | ¥39.9 | ¥0.80/点 | 最受欢迎 |
| 专业包 | 100 点 | ¥69.9 | ¥0.70/点 | 性价比最高 |

---

## 四、支付流程

### 4.1 充值流程

```
用户点击充值
     │
     ▼
选择充值套餐
     │
     ▼
生成充值订单（status: pending）
     │
     ▼
模拟支付确认 ──────────────────────┐
     │                             │
     ▼                             ▼
支付成功                      支付超时（15 分钟）
     │                             │
     ▼                             ▼
点数到账 + 订单完成            订单自动关闭
更新 user_wallets.balance      （status: expired）
```

### 4.2 消费流程

```
用户点击"开始优化"
     │
     ▼
检查登录状态
     │
     ▼
查询点数余额 ── 余额不足 ── 提示充值
     │
     ▼
余额充足
     │
     ▼
扣除 1 点数 + 记录流水
     │
     ▼
执行 AI 优化
     │
     ├─ 成功 → 返回结果
     │
     └─ 失败 → 退回点数
```

---

## 五、数据库设计

### 5.1 用户钱包表 (user_wallets)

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

### 5.2 点数流水表 (point_transactions)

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

### 5.3 充值订单表 (payment_orders)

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

## 六、API 接口

### 6.1 钱包相关

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| GET | `/api/wallet` | 获取当前用户点数余额 | 是 |
| GET | `/api/wallet/transactions` | 点数流水记录（分页） | 是 |

### 6.2 订单相关

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| POST | `/api/payment/create` | 创建充值订单 | 是 |
| GET | `/api/payment/orders` | 用户订单列表（分页） | 是 |
| POST | `/api/payment/{order_no}/confirm` | 确认支付（模拟） | 是 |
| POST | `/api/payment/{order_no}/cancel` | 取消订单 | 是 |

### 6.3 充值套餐

| 方法 | 路径 | 说明 | 认证 |
|------|------|------|------|
| GET | `/api/payment/packages` | 获取可用充值套餐 | 是 |

**套餐数据（硬编码或配置）：**

```json
{
  "packages": [
    {"id": "pkg_10",  "points": 10,  "price_cents": 990,  "label": "10点 ¥9.9"},
    {"id": "pkg_50",  "points": 50,  "price_cents": 3990, "label": "50点 ¥39.9"},
    {"id": "pkg_100", "points": 100, "price_cents": 6990, "label": "100点 ¥69.9"}
  ]
}
```

---

## 七、前端页面

### 7.1 钱包中心

- 当前点数余额（大字号醒目展示）
- 充值按钮（跳转充值页）
- 最近 10 条点数流水

### 7.2 充值页面

- 套餐卡片列表（推荐套餐高亮标记）
- 选择套餐后点击"立即充值"
- 模拟支付确认弹窗
- 支付成功后跳转钱包中心，点数实时到账

### 7.3 点数不足提示

当用户使用功能但点数不足时，弹出提示：

```
点数不足
当前余额：{余额} 点
本次消耗：1 点

[去充值]  [取消]
```

---

## 八、当前阶段说明

本阶段**仅完成功能设计和数据库结构定义**，不实现真实支付对接。具体行为：

| 项目 | 当前实现 |
|------|---------|
| 支付方式 | 模拟支付，点击"确认"即完成 |
| 点数发放 | 充值即时到账，赠送点数注册时发放 |
| 退款 | 暂不支持 |

> 后续如需对接真实支付（微信支付/支付宝），需补充：商户资质申请、支付回调接口、签名验证、对账逻辑等。届时更新本文档。
>
> **安全提示：** 模拟支付接口在生产环境需移除或加权限控制，避免被直接调用绕过真实支付。

---

## 九、版本记录

| 版本 | 日期 | 变更内容 |
|------|------|---------|
| v1.0 | 2026-05-30 | 初始版本，定义积分体系、数据库结构 |
| v1.1 | 2026-05-31 | 移除会员等级体系，统一为"点数"术语，简化消耗规则（每次优化1点），充值套餐对齐 yvshe.md，补充异常处理和安全提示 |

---

*文档版本：v1.1*
*最后更新：2026-05-31*
*关联文档：[CLAUDE.md](../CLAUDE.md) · [yvshe.md](yvshe.md) · [knowledge_base_spec.md](knowledge_base_spec.md)*
