# Git Auto Sync Skill - 使用示例

## 示例1: 在Claude Code中使用

### 场景: 开发新功能并自动提交

**步骤1: 激活skill**
```
用户: "使用 git-auto-sync skill"
```

**步骤2: 开发功能**
```
用户: "创建一个用户注册API,包括邮箱验证功能,完成后自动提交到GitHub"

AI: 我将创建用户注册API并自动提交。

[AI开始工作...]
1. ✓ 创建用户模型 (models/User.js)
2. ✓ 实现注册API端点 (api/auth/register.js)
3. ✓ 添加邮箱验证功能 (utils/email-validator.js)
4. ✓ 创建单元测试 (tests/auth/register.test.js)

[检测到变更...]
检测到以下文件变更:
  - 新增: models/User.js
  - 新增: api/auth/register.js
  - 新增: utils/email-validator.js
  - 新增: tests/auth/register.test.js
  - 修改: api/routes/index.js

[生成commit message...]
📝 Commit: "feat(auth): 添加用户注册API和邮箱验证功能"

[执行提交...]
✓ 文件已暂存
✓ 通过安全检查
✓ 已提交: a1b2c3d
✓ 已推送到 origin/main

查看提交: https://github.com/username/project/commit/a1b2c3d
```

## 示例2: 修复Bug

```
用户: "用户报告登录时出现500错误,帮我找到并修复这个问题"

AI: 我会诊断并修复这个问题。

[分析日志...]
发现问题: 数据库查询语句缺少错误处理

[修复代码...]
✓ 修改: api/auth/login.js (添加try-catch)
✓ 修改: middleware/error-handler.js (改进错误响应)

[自动提交...]
📝 Commit: "fix(auth): 修复登录接口500错误,添加错误处理"
✓ 已提交并推送: b2c3d4e

[运行测试验证修复...]
✓ 所有测试通过
```

## 示例3: 批量任务提交

```
用户: "实现完整的评论系统,包括:
1. 发布评论
2. 回复评论
3. 删除评论
4. 点赞功能"

AI: 我将实现完整的评论系统。

[执行任务...]
Task 1/4: 实现发布评论功能
  ✓ 创建评论模型
  ✓ 实现发布API

Task 2/4: 实现回复功能
  ✓ 添加回复逻辑
  ✓ 更新数据模型

Task 3/4: 实现删除功能
  ✓ 添加删除API
  ✓ 添加权限检查

Task 4/4: 实现点赞功能
  ✓ 创建点赞表
  ✓ 实现点赞/取消API

[所有任务完成,准备提交...]
检测到变更:
  - 新增: models/Comment.js
  - 新增: models/CommentLike.js
  - 新增: api/comments/create.js
  - 新增: api/comments/reply.js
  - 新增: api/comments/delete.js
  - 新增: api/comments/like.js
  - 新增: tests/comments/*.test.js

📝 Commit: "feat(comments): 实现完整的评论系统(发布/回复/删除/点赞)"
✓ 已提交: c3d4e5f
✓ 已推送到远程
```

## 示例4: 项目初始化

```
用户: "这是一个新的React项目,帮我初始化并推送到GitHub"

AI: 我将初始化项目并设置GitHub同步。

[检查Git状态...]
未检测到Git仓库

[初始化Git...]
✓ git init 完成

[创建GitHub仓库...]
请提供以下信息:
  仓库名称: [my-react-app]
  可见性: [private]

[用户确认...]

✓ GitHub仓库已创建: my-react-app
✓ 远程仓库已配置
✓ 初始提交: "chore: 初始化React项目"
✓ 已推送到 https://github.com/username/my-react-app

项目已就绪!后续的变更将自动提交到GitHub。
```

## 示例5: 重构代码

```
用户: "重构用户认证模块,将验证逻辑提取到独立的service"

AI: 我将重构认证模块。

[分析现有代码...]
当前结构:
  api/auth/login.js (包含验证逻辑)
  api/auth/register.js (包含验证逻辑)

[执行重构...]
✓ 创建: services/auth-service.js
✓ 提取验证逻辑到service
✓ 更新: api/auth/login.js (使用service)
✓ 更新: api/auth/register.js (使用service)
✓ 更新测试用例

[验证重构...]
✓ 所有测试通过
✓ 代码覆盖率保持在95%

[自动提交...]
📝 Commit: "refactor(auth): 提取验证逻辑到独立service,提高代码复用性"
✓ 已提交: d4e5f6g
```

## 示例6: 多分支工作流

```
用户: "在feature/payments分支上开发支付功能"

AI: 我将切换到feature分支并开发支付功能。

[检查分支...]
当前分支: main

[创建并切换分支...]
✓ 创建分支: feature/payments
✓ 已切换到 feature/payments

[开发功能...]
✓ 集成Stripe支付API
✓ 创建支付处理器
✓ 添加支付验证

[自动提交...]
📝 Commit: "feat(payments): 集成Stripe支付处理功能"
✓ 已提交到 feature/payments
✓ 已推送到 origin/feature/payments

提示: 功能开发完成后,可以创建Pull Request合并到main分支。
```

## 示例7: 协作场景(处理远程更新)

```
用户: "继续开发订单管理功能"

AI: 开始开发订单管理功能。

[检查远程更新...]
⚠ 检测到远程有新提交

[拉取更新...]
✓ 已拉取远程更新
✓ 自动合并成功
  - 队友添加了新的工具类
  - 更新了依赖包

[继续开发...]
✓ 实现订单创建功能
✓ 实现订单查询功能

[自动提交...]
📝 Commit: "feat(orders): 实现订单创建和查询功能"
✓ 已提交并推送
```

## 示例8: 紧急修复(Hotfix)

```
用户: "生产环境发现严重bug,用户无法支付,紧急修复!"

AI: 立即处理紧急bug修复。

[创建hotfix分支...]
✓ 创建: hotfix/payment-critical
✓ 基于: main分支

[诊断问题...]
发现: 支付金额计算逻辑错误

[快速修复...]
✓ 修复: services/payment-service.js
✓ 添加回归测试

[立即提交和部署...]
📝 Commit: "fix(payments): 🚨 紧急修复支付金额计算错误"
✓ 已提交: e5f6g7h
✓ 已推送到 hotfix/payment-critical

建议: 立即创建PR合并到main并部署到生产环境。
```

## 示例9: 文档更新

```
用户: "更新API文档,添加新的端点说明"

AI: 我将更新API文档。

[编辑文档...]
✓ 更新: docs/api/authentication.md
✓ 更新: docs/api/users.md
✓ 添加: docs/api/payments.md

[自动提交...]
📝 Commit: "docs: 更新API文档,添加支付端点说明"
✓ 已提交: f6g7h8i
```

## 示例10: 配置变更

```
用户: "更新项目依赖,升级到最新版本"

AI: 我将更新项目依赖。

[检查依赖...]
发现可更新的包:
  - react: 17.0.2 → 18.2.0
  - express: 4.17.1 → 4.18.2

[更新依赖...]
✓ 运行: npm update
✓ 测试所有功能
✓ 所有测试通过

[自动提交...]
检测到变更:
  - 修改: package.json
  - 修改: package-lock.json

📝 Commit: "chore: 升级项目依赖到最新稳定版本"
✓ 已提交: g7h8i9j
```

## 命令速查表

| 用户意图 | 说法示例 | AI行为 |
|---------|---------|--------|
| 自动提交 | "完成后自动提交" | 任务完成后立即提交 |
| 推送到GitHub | "提交到GitHub" | 提交并推送到远程 |
| 初始化项目 | "初始化并创建GitHub仓库" | 创建仓库并配置 |
| 查看状态 | "查看Git状态" | 显示仓库和同步状态 |
| 指定分支 | "提交到dev分支" | 切换到指定分支提交 |
| 自定义message | "提交信息为xxx" | 使用指定的commit message |

## AI自动识别模式

AI会根据上下文自动识别何时提交:

- ✅ **任务完成**: 用户说"完成了"、"搞定"
- ✅ **显式请求**: "提交"、"commit"、"推送"
- ✅ **阶段完成**: 完成一组相关任务
- ✅ **测试通过**: 所有测试通过后
- ✅ **用户确认**: 用户表示满意当前实现

## 最佳实践

1. **清晰的任务描述**: 告诉AI具体在做什么,commit message会更准确
2. **原子提交**: 每次提交一个逻辑变更
3. **及时同步**: 重要变更立即推送
4. **分支使用**: 大功能使用feature分支
5. **定期检查**: 查看git log验证提交历史

---

💡 **提示**: 这些示例展示了Git Auto Sync skill的强大功能。在实际使用中,只需自然地描述你的需求,AI会自动处理版本控制!
