# Dotfiles

个人开发环境配置，使用 [Dotbot](https://github.com/anishathalye/dotbot) 管理 symlink，所有外部依赖通过 Git submodule 引入。

## 快速开始

```bash
# 1. 克隆仓库
git clone git@github.com:DDLdancer/dotfiles.git ~/.dotfiles

# 2. 首次安装（会安装 zsh、tmux、fzf、i3 等依赖包 + Oh My Zsh）
cd ~/.dotfiles && ./omz-install.sh

# 3. 重要：进入 zsh 后用 exit 或 Ctrl+D 退出，让脚本继续执行

# 4. 创建本机专属配置文件（不会被 git 追踪）
touch ~/.dotfiles/specified-settings.sh

# 后续更新配置后，只需运行：
./install.sh
```

## 目录结构

```
~/.dotfiles/
├── install.sh                # Dotbot 启动脚本，运行后创建所有 symlink
├── install.conf.yaml         # Dotbot 配置：定义 symlink 映射关系
├── omz-install.sh            # 首次完整安装脚本（apt 包 + Oh My Zsh + dotbot）
├── .gitmodules               # Git submodule 声明
│
├── vimrc                     # Vim 配置 → ~/.vimrc
├── ideavimrc                 # IdeaVim 配置（JetBrains） → ~/.ideavimrc
├── zshrc                     # Zsh 配置 → ~/.zshrc
├── tmux.conf                 # Tmux 配置 → ~/.tmux.conf
├── gitconfig                 # Git 基础配置 → ~/.config/git/config
├── alacritty.toml            # Alacritty 终端配置
├── gnome-terminal.dconf      # GNOME Terminal profile（i3 入口按屏幕选 profile）
├── i3.conf                   # i3 窗口管理器配置
├── i3blocks.conf             # i3blocks 状态栏配置
├── aria2.conf                # aria2 下载工具配置
├── bashrc                    # Bash 配置（备用）
├── aliases.sh                # Shell 别名
├── shell-settings.sh         # 通用 Shell 设置
├── specified-settings.sh     # 本机专属设置（不追踪）
│
├── scripts/                  # 辅助脚本
│   ├── mouse-scroll.sh
│   ├── mouse-warp-on-focus.sh
│   └── terminal.sh           # 按 i3 当前屏幕选 GNOME Terminal profile
│
└── submodules/               # 所有 Git submodule
    ├── dotbot/               # Dotbot 本体
    ├── alacritty-theme/      # Alacritty 主题
    ├── gdb-dashboard/        # GDB 美化界面
    ├── i3blocks-contrib/     # i3blocks 插件集合
    ├── vim-plugin/           # Vim 插件（见下方）
    └── zsh-plugin/           # Zsh 插件
        ├── zsh-autosuggestions/
        └── zsh-syntax-highlighting/
```

## 架构说明

### 核心机制

本项目**不使用** vim-plug、Vundle 等插件管理器。架构如下：

1. **Git submodule** — 所有外部依赖（Vim 插件、Zsh 插件、主题等）以 submodule 形式存放在 `submodules/` 下
2. **Dotbot** — 通过 `install.conf.yaml` 定义 symlink 映射，运行 `install.sh` 后自动创建
3. **Vim 8 原生包管理** — 插件 symlink 到 `~/.vim/pack/default/start/<name>`，Vim 启动时自动加载

### Symlink 映射一览

| 源 (仓库内) | 目标 (系统路径) |
|---|---|
| `vimrc` | `~/.vimrc` |
| `zshrc` | `~/.zshrc` |
| `tmux.conf` | `~/.tmux.conf` |
| `gitconfig` | `~/.config/git/config` |
| `alacritty.toml` | `~/.config/alacritty/alacritty.toml` |
| `i3.conf` | `~/.config/i3/config` |
| `i3blocks.conf` | `~/.config/i3blocks/config` |
| `aria2.conf` | `~/.aria2/aria2.conf` |
| `ideavimrc` | `~/.ideavimrc` |
| `submodules/gdb-dashboard/.gdbinit` | `~/.gdbinit` |
| `submodules/vim-plugin/*` | `~/.vim/pack/default/start/*` |
| `submodules/zsh-plugin/*` | `~/.oh-my-zsh/custom/plugins/*` |
| `submodules/alacritty-theme` | `~/.config/alacritty/themes` |
| `submodules/i3blocks-contrib` | `~/.config/i3blocks` |

本机专属 Git 配置（如工作邮箱、`maintenance.repo` 等）写入真实的 `~/.gitconfig`，不追踪；Git 会同时读取 `~/.config/git/config` 并以 `~/.gitconfig` 覆盖，`git config --global` 也不会再改写仓库文件。

### GNOME Terminal

`gnome-terminal.dconf` 保存两个 profile（`youcheng` 2K 12pt / `youcheng-4k` 4K 18.45pt，均对齐 Alacritty `dark_plus` 配色）。`./install.sh` 通过 `dconf load /org/gnome/terminal/legacy/ < gnome-terminal.dconf` 导入；`i3.conf` 的 `$mod+Return` 调用 `scripts/terminal.sh`，按 i3 focused output 自动选择 profile。

## Vim 插件

使用 Vim 8 原生包管理 + Git submodule。插件配置在 `vimrc` 的 `Plugin Settings` 部分。

### 当前插件列表

| 插件 | 用途 | 快捷键 |
|---|---|---|
| [gruvbox](https://github.com/morhetz/gruvbox) | 配色方案 | — |
| [nerdtree](https://github.com/preservim/nerdtree) | 文件树 | — |
| [nerdtree-git-plugin](https://github.com/Xuyuanp/nerdtree-git-plugin) | NERDTree Git 状态图标 | — |
| [vim-gitgutter](https://github.com/airblade/vim-gitgutter) | 行号旁显示 Git diff | `ghp` 预览 hunk |
| [vim-polyglot](https://github.com/sheerun/vim-polyglot) | 多语言语法高亮 | — |
| [fzf](https://github.com/junegunn/fzf) | 模糊搜索核心 | — |
| [fzf.vim](https://github.com/junegunn/fzf.vim) | fzf Vim 集成 | `Ctrl+P` 搜文件, `gb` Buffers, `grg` Ripgrep |
| [markdown-preview.vim](https://github.com/iamcco/markdown-preview.vim) | Markdown 浏览器实时预览 | `gmp` 开始预览, `gms` 停止预览 |

### 添加 Vim 插件

三步操作：

```bash
# 1. 添加 submodule
cd ~/.dotfiles
git submodule add https://github.com/AUTHOR/PLUGIN.git submodules/vim-plugin/PLUGIN

# 2. 在 install.conf.yaml 的 link 段中添加一行：
#    ~/.vim/pack/default/start/PLUGIN: submodules/vim-plugin/PLUGIN

# 3. 运行 dotbot 创建 symlink
./install.sh
```

可选：在 `vimrc` 的 `Plugin Settings` 部分添加插件配置。

### 删除 Vim 插件

```bash
# 1. 移除 submodule
git submodule deinit -f submodules/vim-plugin/PLUGIN
git rm -f submodules/vim-plugin/PLUGIN
rm -rf .git/modules/submodules/vim-plugin/PLUGIN  # 或对应的 modules 路径

# 2. 从 install.conf.yaml 中删除对应的 symlink 行

# 3. 从 vimrc 中删除相关配置（如有）

# 4. 运行 dotbot
./install.sh
```

### 更新插件

```bash
# 更新所有 submodule
git submodule update --remote --merge

# 或更新单个插件
cd submodules/vim-plugin/PLUGIN && git pull origin master
```

## 其他说明

- `ideavimrc` 使用的是 IdeaVim 自身的 `Plug` 模拟语法，与实际 Vim 插件管理无关
- `specified-settings.sh` 用于存放本机专属设置（如代理、PATH 等），已被 `.gitignore` 忽略
- `omz-install.sh` 只需首次安装时运行一次；后续配置变更只需 `./install.sh`
- Leader 键设置为 `g`（`let mapleader = "g"`）
