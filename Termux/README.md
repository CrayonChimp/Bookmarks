# Termux 配置备份

本目录用于备份和恢复 Termux 的个人配置。无需新建仓库，可直接把本目录中的文件放进现有 GitHub 仓库。

## 文件

- `termux-config.tar.gz`：包含 `.zshrc`、`.termux/colors.properties`、`.termux/termux.properties`。
- 本 `README.md`：新手机恢复步骤。

备份不包含 SSH 私钥、命令历史、已安装软件或软件二进制文件。

## 恢复步骤

### 1. 安装基础软件

在新手机安装 Termux（建议与原手机使用相同发行渠道），打开 Termux 后执行：

```bash
pkg update
pkg install zsh openssh tmux
```

如果你的电脑端已配置 OpenCode，手机端不需要安装 OpenCode；`oc` 命令会通过 SSH 连接电脑，并在电脑上的 tmux 会话中启动或恢复 OpenCode。

### 2. 将备份文件放到手机

从 GitHub 下载 `termux-config.tar.gz`，放到手机的 Download 文件夹。

在 Termux 中执行：

```bash
termux-setup-storage
```

按提示授予存储权限。

### 3. 解压配置

```bash
tar -xzf ~/storage/downloads/termux-config.tar.gz -C "$HOME"
```

这会恢复：

- `~/.zshrc`
- `~/.termux/colors.properties`
- `~/.termux/termux.properties`

### 4. 设置默认 Shell 并重新加载配置

```bash
chsh -s zsh
source ~/.zshrc
termux-reload-settings
```

如果 `chsh` 提示需要重新启动会话，关闭并重新打开 Termux。

## 重新配置 SSH

SSH 私钥没有包含在备份中。新手机上重新生成密钥：

```bash
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519 -C "termux-to-popos"
```

然后把新生成的公钥 `~/.ssh/id_ed25519.pub` 添加到电脑用户的 `~/.ssh/authorized_keys`。

确认新手机可以连接电脑后，`.zshrc` 中的 `oc` 命令即可使用：

```bash
oc
```

注意：如果电脑的 Tailscale IP 或 SSH 用户名发生变化，需要相应修改 `~/.zshrc` 中 `oc()` 函数里的连接地址。

## 当前配置摘要

- 提示符颜色：`#C66A24`
- Termux 背景：`#EBE5D2`
- Termux 前景：`#40372D`
- Termux 光标颜色：`#C66A24`
- 光标样式：竖线（bar）
- 光标闪烁周期设置：300 ms
- Shell：Zsh
- 快捷命令：`oc`（SSH 到电脑并连接/恢复 tmux 的 `opencode` 会话）
