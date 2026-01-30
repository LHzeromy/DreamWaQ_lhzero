# TensorBoard 快捷启动工具 (tb)

一个简单易用的 TensorBoard 管理工具，支持历史记录、快速访问和路径管理。

---

## 📦 一键安装

```bash
# 下载并安装
curl -fsSL https://raw.githubusercontent.com/YOUR_REPO/tb/main/install.sh | bash

# 或者手动安装（见下方）
```

---

## 🔧 手动安装

### 步骤 1: 下载脚本

```bash
# 创建目录
mkdir -p ~/.local/bin

# 下载脚本（或复制 tb 文件内容）
# 如果是本地复制：
cp /path/to/tb ~/.local/bin/tb
```

### 步骤 2: 添加执行权限

```bash
chmod +x ~/.local/bin/tb
```

### 步骤 3: 添加到 PATH

```bash
# 添加到 bashrc
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc

# 如果用 zsh
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

### 步骤 4: 验证安装

```bash
tb
```

---

## 📋 功能说明

| 快捷键 | 功能 |
|--------|------|
| `1` | 输入新路径启动 TensorBoard |
| `2` | 从历史记录快速选择 |
| `3` | 管理历史记录（编辑/删除）|
| `4` | 清空所有历史 |
| `q` | 退出程序 |

### 管理历史时的操作

| 命令 | 说明 | 示例 |
|------|------|------|
| `e<序号>` | 编辑别名 | `e1` 编辑第1条的别名 |
| `d<序号>` | 删除记录 | `d2` 删除第2条记录 |
| `b` | 返回主菜单 | - |

---

## 🚀 使用方法

### 交互模式（推荐）

```bash
tb
```

界面示例：
```
============================================================
           🔥 TensorBoard 快捷启动程序
============================================================

📋 主菜单:
  [1] 输入新路径启动 TensorBoard
  [2] 从历史记录选择
  [3] 管理历史记录 (编辑/删除)
  [4] 清空所有历史
  [q] 退出
```

### 命令行模式

```bash
# 直接指定路径
tb /path/to/your/logs

# 指定路径和端口
tb /path/to/your/logs 6007
```

---

## 📁 数据存储

历史记录保存在：`~/.config/tb_launcher/history.json`

如需备份或迁移，只需复制此文件。

---

## ⚙️ 依赖

- Python 3.6+
- TensorBoard (`pip install tensorboard`)

---

## ❓ 常见问题

### Q: 提示 "tensorboard 命令未找到"

```bash
pip install tensorboard
# 或
pip install tensorboard --user
```

### Q: 端口被占用

启动时输入其他端口号，如 `6007`、`6008` 等。

### Q: 如何删除此工具

```bash
rm ~/.local/bin/tb
rm -rf ~/.config/tb_launcher
```

---

## 📝 更新日志

- **2026-01-30**: 初始版本
  - 支持路径管理
  - 历史记录功能
  - 别名编辑功能

---

*Made with ❤️ for easier TensorBoard management*
