# VBDog — AI 创作者 Prompt 分享社区

基于 HarmonyOS 的 AI Prompt 创作者社区平台，面向 Claude / ChatGPT / Copilot 等 AI 工具的用户，提供 Prompt 发布、发现、分享与社交互动功能。

> **核心创新**：VBDog 的全部代码（148 次 Git 提交）均通过 *VBconnect Agent* 移动端 App 远程控制 PC 端 Claude CLI 完成，是对"移动编程智能体"开发范式的一次完整验证。

---

## 项目背景

VBDog 是 **移动编程智能体** 生态系统的一部分。该系统由三个紧密协作的模块组成：

| 模块 | 仓库 | 定位 |
|------|------|------|
| **VBconnect Agent** | [agent](https://gitee.com/gao-shengming/agent) | 鸿蒙手机端编程智能体 App |
| **Bridge** | [bridge](https://gitee.com/gao-shengming/bridge) | PC 端 Node.js 桥接服务（WebSocket + Claude CLI + SQLite） |
| **VBDog** | 本仓库 | AI Prompt 社交社区（远程开发的验证应用） |

开发流程：手机端输入自然语言 → Bridge 转发到 Claude CLI → AI 在 PC 端生成代码 → 实时流式返回手机端展示 → 编译验证 → Git 提交。

---

## 功能模块

VBDog 共 8 大功能模块，12 个独立页面：

### 1. Feed 发现页
- 瀑布流双列布局（交错排列，类似小红书/抖音）
- 6 个分类筛选：推荐 / Prompt / Skill / VibeCoding / 教程 / 工具
- 最新 / 最热排序，下拉刷新
- 热门帖子徽章（🔥 热门，点赞 > 5000）
- 离线降级（Mock 数据备用）

### 2. 帖子详情
- 完整内容展示：作者信息、标题、正文、分类标签、Prompt 原文（等宽字体 + 一键复制）
- 社交互动：点赞（❤️ 1.8 倍缩放动画）、收藏（⭐）、评论、分享（复制到剪贴板）
- 评论回复系统（嵌套展示、删除自己的评论、评论点赞）
- 相似帖子推荐（同标签，最多 3 篇）

### 3. 帖子发布
- 编辑器：标题 + 描述 + Prompt 原文 + 分类 + 目标模型
- 草稿自动保存（每 10 秒持久化到 DataStore）
- 改编功能（从其他帖子改编，标注来源）

### 4. 搜索
- 全文搜索帖子（标题 + 描述 + Prompt 内容）
- 搜索历史持久化
- 标签可点击跳转搜索

### 5. 用户系统
- 登录 / 注册（手机号 + 昵称）
- 彩色头像（基于用户名哈希分配 10 种颜色）
- 个人主页：帖子列表、关注数 / 粉丝数（可点击展开列表）、等级进度
- 等级系统：🌱 新手 → ⭐ 进阶 → 💎 大师 → 🏆 传奇
- 关注 / 取关

### 6. 私信 & 通知
- 私信对话列表 + 聊天界面
- 通知中心（点赞 / 评论 / 关注 / 私信通知，双 Tab 切换）

### 7. 管理后台
- 超级管理员（手机号 `00000000000` 登录）
- 删除任意帖子和评论
- 管理后台仪表盘

### 8. 其他
- 深色模式 / 浅色模式切换（偏好持久化）
- 离线操作队列（断网时暂存操作，恢复后自动批量同步）
- 全局空状态提示

---

## 技术栈

| 层 | 技术 |
|---|------|
| 框架 | HarmonyOS ArkTS / ArkUI |
| 架构 | MVVM（Models / ViewModels / Pages） |
| 通信 | WebSocket（通过 ApiClient 封装，30+ API 方法） |
| 存储 | DataStore（偏好 + 离线队列持久化） |
| 后端 | Node.js Bridge（WebSocket + better-sqlite3，9 张表） |
| 构建 | Hvigor / DevEco Studio |

---

## 项目结构

```
entry/src/main/ets/
├── common/
│   ├── ApiClient.ets        # WebSocket API 封装（30+ 方法）
│   ├── Constants.ets        # 全局常量
│   ├── MockData.ets         # 离线 Mock 数据
│   ├── Models.ets           # 数据模型（Post / Comment / User / VNotification）
│   ├── OfflineQueue.ets     # 离线操作队列
│   └── UserManager.ets      # 用户状态管理（DataStore 持久化）
├── entryability/
│   └── EntryAbility.ets     # 应用入口
├── pages/
│   ├── FeedPage.ets         # Feed 发现页（瀑布流）
│   ├── PostDetailPage.ets   # 帖子详情 + 评论
│   ├── CreatePage.ets       # 发布帖子 + 草稿
│   ├── SearchPage.ets       # 搜索
│   ├── NotificationsPage.ets# 通知中心
│   ├── MessagesPage.ets     # 私信对话
│   ├── ProfilePage.ets      # 个人主页
│   ├── UserPage.ets         # 他人主页
│   ├── LoginPage.ets        # 登录注册
│   ├── EditProfilePage.ets  # 编辑资料
│   ├── SettingsPage.ets     # 设置（深色模式等）
│   ├── CollectionPage.ets   # 收藏列表
│   └── AdminPage.ets        # 管理员后台
│   └── Index.ets            # 主容器（Tab 导航）
```

---

## 相关仓库

- **VBconnect Agent** — 鸿蒙编程智能体 App：[https://gitee.com/gao-shengming/agent](https://gitee.com/gao-shengming/agent)（49 commits）
- **Bridge** — PC 端桥接服务：[https://gitee.com/gao-shengming/bridge](https://gitee.com/gao-shengming/bridge)（24 commits）
- **VBDog** — 本仓库：[https://gitee.com/gao-shengming/task](https://gitee.com/gao-shengming/task)（148 commits）

---

## 开发日志

- **2026.06.13 – 06.15**：Bridge 基础服务搭建（WebSocket + Claude CLI + SQLite），Agent 初始 UI
- **2026.06.16 – 06.17**：Agent 功能增强（快捷指令、主题、搜索），VBDog 选题规划
- **2026.06.22**：Bridge 添加 VBDog 后端 API（6 张表 + 种子数据）
- **2026.06.23**：**核心开发日** — 通过 Agent 远程完成 VBDog 全部 12 个页面（30 次提交）
- **2026.06.24**：Agent 重大升级（多会话、编译进度、仪表盘、深色模式、Markdown 渲染）
- **2026.06.25**：全面优化与 Bug 修复（跨 Tab 通知、Git 状态标记、离线队列、管理员系统）
- **2026.06.26**：收尾（离线队列完善、等级系统、代码整理、项目报告）

---

> 作者：高晟铭（202421332087） · 软件 2413 · 移动软件开发实践课程项目 · 2026 年 6 月