# Git Auto Sync - 安装完成指南

## ✅ 安装成功!

您的Git Auto Sync skill已成功安装到:
```
~/.claude/skills/git-auto-sync/
```

---

## 🚀 如何在项目中使用

### 方法1: 在Claude Code对话中使用 (推荐)

只需在对话中自然地提及您的需求,Claude会自动使用这个skill:

#### 示例1: 初始化新项目
```
你: "使用git-auto-sync,帮我初始化这个项目并创建GitHub仓库"

Claude会:
1. 检查是否为Git仓库,如果不是则初始化
2. 询问GitHub仓库信息(名称、可见性)
3. 创建GitHub仓库
4. 配置远程仓库
5. 创建初始提交并推送
```

#### 示例2: 开发功能并自动提交
```
你: "创建一个用户登录API,完成后自动提交到GitHub"

Claude会:
1. 实现登录API功能
2. 自动检测文件变更
3. 生成commit message: "feat(auth): 添加用户登录API"
4. 执行提交并推送到GitHub
5. 返回commit链接
```

#### 示例3: 修复Bug
```
你: "修复支付接口的金额计算错误,修复后自动提交"

Claude会:
1. 诊断并修复问题
2. 生成commit: "fix(payment): 修复金额计算逻辑错误"
3. 自动提交并推送
```

---

### 方法2: 直接使用命令行脚本

如果您想手动使用这些脚本:

#### 自动提交当前变更
```bash
~/.claude/skills/git-auto-sync/scripts/auto-commit.sh
```

#### 使用自定义提交信息
```bash
~/.claude/skills/git-auto-sync/scripts/auto-commit.sh "feat: 添加新功能"
```

#### 创建GitHub仓库(交互式)
```bash
~/.claude/skills/git-auto-sync/scripts/repo-manager.sh create
```

#### 完整同步(提交+推送)
```bash
~/.claude/skills/git-auto-sync/scripts/full-sync.sh
```

#### 查看仓库状态
```bash
~/.claude/skills/git-auto-sync/scripts/repo-manager.sh status
```

---

### 方法3: 创建命令别名(可选)

在 `~/.zshrc` 或 `~/.bashrc` 中添加:

```bash
# Git Auto Sync 别名
alias gas-commit='~/.claude/skills/git-auto-sync/scripts/auto-commit.sh'
alias gas-sync='~/.claude/skills/git-auto-sync/scripts/full-sync.sh'
alias gas-repo='~/.claude/skills/git-auto-sync/scripts/repo-manager.sh'
alias gas-status='~/.claude/skills/git-auto-sync/scripts/repo-manager.sh status'
```

然后重新加载配置:
```bash
source ~/.zshrc  # 或 source ~/.bashrc
```

使用别名:
```bash
gas-commit           # 自动提交
gas-commit "fix: xxx" # 自定义提交信息
gas-sync             # 完整同步
gas-repo create      # 创建仓库
gas-status           # 查看状态
```

---

## 📋 使用前准备

### 1. 确保GitHub CLI已认证

检查认证状态:
```bash
gh auth status
```

如果未认证,运行:
```bash
gh auth login
```

按提示完成认证流程:
- 选择 GitHub.com
- 选择 HTTPS
- 选择登录方式(浏览器或token)

### 2. 配置Git用户信息(如果还没有)

```bash
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

---

## 🎯 实际使用流程演示

### 场景: 在现有项目中使用

假设您正在开发一个项目,位于 `/Users/song/my-project`:

#### 步骤1: 进入项目目录
```bash
cd /Users/song/my-project
```

#### 步骤2: 在Claude Code中说
```
你: "使用git-auto-sync skill,帮我检查这个项目的Git状态"

Claude: 让我检查项目状态...
[运行 repo-manager.sh status]

当前状态:
✓ Git仓库: 已初始化
✓ 当前分支: main
✓ 最新提交: a1b2c3d
✓ 远程仓库: https://github.com/username/my-project
```

#### 步骤3: 开发功能
```
你: "添加用户注册功能,完成后自动提交"

Claude: 我将实现用户注册功能并自动提交。

[开发代码...]
✓ 创建: src/api/register.js
✓ 修改: src/routes/index.js
✓ 添加测试: tests/register.test.js

[自动提交...]
📝 Commit: "feat(auth): 添加用户注册API端点"
✓ 已提交: b2c3d4e
✓ 已推送到 origin/main
✓ 查看: https://github.com/username/my-project/commit/b2c3d4e
```

#### 步骤4: 继续开发
```
你: "添加邮箱验证功能"

Claude: [实现功能...]
📝 Commit: "feat(auth): 添加邮箱验证功能"
✓ 已提交并推送
```

---

## 🔧 可选配置

### 创建项目级配置文件

在您的项目根目录创建 `.git-auto-sync.yml`:

```bash
cp ~/.claude/skills/git-auto-sync/config.example.yml .git-auto-sync.yml
```

然后编辑配置文件自定义行为:

```yaml
# 简化配置示例
commit:
  mode: auto              # 自动提交模式
  conventional: true      # 使用约定式提交

sync:
  auto_push: true         # 自动推送到远程
  default_branch: main    # 默认分支

github:
  auto_create: true       # 自动创建仓库
  default_visibility: private  # 默认私有仓库

security:
  check_sensitive: true   # 检查敏感文件
  check_large_files: true # 检查大文件
```

---

## 💡 使用技巧

### 1. 清晰的任务描述
告诉Claude具体在做什么,commit message会更准确:

❌ **不好**: "改一下代码"
✅ **好**: "修复登录接口的token验证错误"

### 2. 明确提交意图
```
✅ "完成后自动提交"
✅ "完成后提交到GitHub"
✅ "实现xxx功能并自动同步"
```

### 3. 批量任务提交
对于大功能,可以让Claude完成所有子任务后统一提交:
```
你: "实现完整的评论系统(发布/回复/删除/点赞),全部完成后统一提交"
```

### 4. 分支管理
```
你: "在feature/new-ui分支上开发新界面"
Claude会自动切换到该分支并在该分支上提交
```

---

## 🎉 快速验证安装

运行这个命令验证一切正常:

```bash
# 测试脚本是否可执行
~/.claude/skills/git-auto-sync/scripts/auto-commit.sh --help

# 检查GitHub CLI
gh auth status

# 查看skill文件
cat ~/.claude/skills/git-auto-sync/SKILL.md | head -20
```

---

## 📚 更多资源

- **快速开始**: `~/.claude/skills/git-auto-sync/QUICKSTART.md`
- **使用示例**: `~/.claude/skills/git-auto-sync/EXAMPLES.md`
- **完整文档**: `~/.claude/skills/git-auto-sync/README.md`
- **配置参考**: `~/.claude/skills/git-auto-sync/config.example.yml`

---

## 🆘 遇到问题?

### Q1: Claude没有使用这个skill?
**解决**: 在对话中明确提及 "使用git-auto-sync skill" 或 "自动提交"

### Q2: 脚本无法执行?
**解决**:
```bash
chmod +x ~/.claude/skills/git-auto-sync/scripts/*.sh
```

### Q3: GitHub CLI未认证?
**解决**:
```bash
gh auth login
```

### Q4: 推送被拒绝?
**解决**: 先拉取远程更新
```bash
git pull origin main
```

---

## 🎊 开始使用吧!

现在您可以:

1. **打开任意项目目录**
2. **在Claude Code中对话**
3. **让Claude帮您开发功能**
4. **自动提交到GitHub**

享受智能化的Git工作流! 🚀

---

**安装位置**: `~/.claude/skills/git-auto-sync/`
**文档查看**: `cat ~/.claude/skills/git-auto-sync/README.md`
**立即开始**: 在Claude Code中说 "使用git-auto-sync,帮我初始化项目"
