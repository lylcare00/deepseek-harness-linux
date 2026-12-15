# DeepSeek Harness Desktop for Linux

[English](#english) | [简体中文](#简体中文)

---

## 简体中文

基于官方开源仓库 [deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness) 源码构建的非官方 **Linux (`amd64`) `.deb` 安装包**（适用于 Ubuntu、Debian 及各类 Debian 系发行版），并针对 Linux GNOME / Wayland 桌面环境修复了 4 项上游原生体验问题。

> **免责声明**：本项目为社区非官方构建，非 DeepSeek 官方发布。上游源码与商标版权归 DeepSeek 所有，遵循上游 MIT 许可证。

### 已包含的 Linux 桌面修复

1. **顶部状态栏系统托盘图标**：启用 Linux 下的 `DesktopTray`（基于 `libayatana-appindicator3-1` / `ubuntu-appindicators`），运行期间在顶部栏显示托盘图标，支持右键「打开 / 退出」。
2. **点窗口 `×` 彻底退出**：修复上游 Linux 下关闭窗口仅隐身驻留后台、无法退出的问题；点击窗口 `×` 直接走完整清理流程退出进程。
3. **补全 GNOME 全套标准尺寸图标**：打包内置 `16x16` 至 `1024x1024` 全部 9 档 `hicolor` 图标，解决 GNOME 桌面因只含 `1024x1024` 导致 Dock 与应用菜单图标空白的问题。
4. **修复 Wayland 下 Dock 重复图标**：在 `.desktop` 入口中精确设置 `StartupWMClass=deepseek-ai-dsh-desktop`，打开窗口不再在 Dock 额外冒出第二个齿轮图标。

### 下载与安装（Linux x86_64 `.deb`）

1. 前往 [**Releases 页面**](https://github.com/lylcare00/deepseek-harness-linux/releases/latest) 下载最新的 `deepseek-harness_<version>_amd64.deb` 与 `SHA256SUMS.txt`。
2. 校验完整性并安装：

```bash
sha256sum -c SHA256SUMS.txt
sudo apt install -y ./deepseek-harness_0.3.0-rc.2_amd64.deb
```

> 提示：Ubuntu 24.04 GNOME 默认自带 `ubuntu-appindicators` 与 `libayatana-appindicator3-1`；如使用精简桌面未显示托盘，可安装 `sudo apt install -y libayatana-appindicator3-1`。

### 卸载

```bash
sudo apt remove -y deepseek-harness
```

（用户配置保存在 `~/.dsh` 与 `~/.config/@deepseek-ai/dsh-desktop`，卸载软件包不会删除你的本地会话与配置。）

### 自行从官方源码复现构建

所有改动均完整记录在 [`patches/0001-ubuntu-linux-tray-close-and-deb.patch`](patches/0001-ubuntu-linux-tray-close-and-deb.patch)，可在任何 Linux x64 机器上复现构建：

```bash
sudo apt install -y git curl imagemagick build-essential python3
git clone https://github.com/lylcare00/deepseek-harness-linux.git
cd deepseek-harness-linux
bash scripts/build-ubuntu-deb.sh
```

构建产物与校验文件将输出至 `./dist/`。

---

## English

Unofficial **Linux (`amd64`) `.deb` builds** compiled from the official open-source [deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness) repository (for Ubuntu, Debian, and Debian-based Linux distributions), with 4 Linux desktop fixes baked in for GNOME / Wayland.

> **Disclaimer**: Community-maintained unofficial build, not affiliated with DeepSeek. Upstream source code and copyrights belong to DeepSeek under the MIT License.

### Linux Desktop Fixes Included

1. **System tray icon on Linux**: Enables `DesktopTray` on Linux (`resources/icon.png`) via AppIndicator / StatusNotifierItem with Open & Quit menu entries.
2. **Clean quit on window close (`×`)**: Fixes the upstream behavior where closing the window on Linux hid it silently in the background; clicking `×` now triggers a clean `app.quit()`.
3. **Complete hicolor icon set (`16px–1024px`)**: Ships all standard sizes (`16`, `24`, `32`, `48`, `64`, `128`, `256`, `512`, `1024`) under `/usr/share/icons/hicolor/` so GNOME Dock and App Menu always render the icon cleanly.
4. **Wayland Dock window association**: Sets `StartupWMClass=deepseek-ai-dsh-desktop` in `deepseek-harness.desktop` to prevent duplicate gear icons on GNOME Wayland.

### Download & Install

Download `deepseek-harness_0.3.0-rc.2_amd64.deb` and `SHA256SUMS.txt` from [**GitHub Releases**](https://github.com/lylcare00/deepseek-harness-linux/releases/latest):

```bash
sha256sum -c SHA256SUMS.txt
sudo apt install -y ./deepseek-harness_0.3.0-rc.2_amd64.deb
```

### Reproducible Build from Upstream Source

All source modifications are auditable in [`patches/0001-ubuntu-linux-tray-close-and-deb.patch`](patches/0001-ubuntu-linux-tray-close-and-deb.patch):

```bash
sudo apt install -y git curl imagemagick build-essential python3
git clone https://github.com/lylcare00/deepseek-harness-linux.git
cd deepseek-harness-linux
bash scripts/build-ubuntu-deb.sh
```

### License

MIT License — see [LICENSE](LICENSE). Upstream project: [deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness).
