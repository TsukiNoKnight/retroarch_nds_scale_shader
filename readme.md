# nds scale shader
## 背景介绍

在 RetroArch 中模拟 Nintendo DS 游戏时，核心仅提供"左右排列"或"混合布局"两种横屏布局选项。与 Drastic 或 MelonDS 等独立模拟器相比——这些模拟器允许自由设置双屏位置和大小——RetroArch 的布局选项过于局限，无法充分利用横屏下的显示空间。

例如，在 2400×1080 的典型安卓手机屏幕上，将两个 256×192 的屏幕分别缩放至 1280×960 (5倍) 和 1024×768 (4倍) 可以完美适配屏幕。同样，在 1920×1080 的典型安卓掌机屏幕上，缩放至 1024×768 (4倍) 和 768×576 (3倍) 也能理想地利用可用空间。这样的配置比双屏等比例缩放更能有效利用屏幕空间。

然而，由于核心向前端提供的是拼接后的完整画面而非两个独立的屏幕缓冲区，RetroArch 本身无法实现双屏独立缩放。为此，我们通过自定义着色器实现了这一功能。此外，由于双屏缩放比例不同，内置的 `lcd3x` 等屏幕着色器无法正常使用，因此本着色器还内置实现了 lcd3x 效果。

有人可能会问：为什么不直接使用独立模拟器？主要原因是，我希望在启动 DS 游戏时能够直接加载上次游玩的即时存档（savestate）。在安卓独立模拟器中，只有 Drastic 支持通过桌面快捷方式实现这一功能——但为整个 DS 游戏库创建快捷方式并不现实。此外，使用 ES-DE 或 Beacon 等前端启动器时，连这种变通方法也无法实现。
## 使用指南

1. 将本项目文件放入 RetroArch 着色器目录，建议为此创建一个新的子文件夹
2. 在 RetroArch 中进入 **设置 → 视频**，禁用**整数缩放**，将**宽高比**设置为**全屏**
3. 在**快捷菜单 → 独立配置**中选择**保存核心独立配置**
4. 在核心设置（如 melonDS 或其他 DS 核心）中，进入**快捷菜单 → 核心选项 → 屏幕**，将**屏幕布局**设置为**Left/Right**
5. 在**快捷菜单 → 着色器设置**中，加载 `nds_landscape_scale_lcd3x.glslp` 预设文件
6. 根据需要调整以下着色器参数：
   - `screen_left_gap`（左侧边距）
   - `screen_middle_gap`（两个屏幕之间间距）
   - `top_screen_scale`（上屏缩放比例）
   - `bottom_screen_scale`（下屏缩放比例）
   
   默认参数针对 2400×1080 屏幕进行了优化
7. 通过**快捷菜单 → 着色器设置 → 保存预设**保存着色器配置

特别鸣谢 B站UP主 **脑浆油条** 为本项目提供的技术咨询和支持。

## 效果展示
RA 缩放效果：
![alt text](img/ra_scale.jpg)
本Shader 缩放效果：
![alt text](img/shader_scale.jpg)

## Background

When emulating Nintendo DS games in RetroArch, the core only offers two layouts for horizontal screens: "Left/Right" or "Hybrid." Compared to standalone emulators like Drastic or MelonDS—which allow flexible positioning and resizing of both screens—RetroArch’s layout options are too limited to make full use of the screen space in landscape mode.

For example, on a typical Android phone display with a resolution of 2400×1080, scaling the two 256×192 screens to 1280×960 (5x) and 1024×768 (4x) fits perfectly. Similarly, on a typical Android handheld with a 1920×1080 screen, scaling to 1024×768 (4x) and 768×576 (3x) can also make ideal use of the available space. Such configurations utilize screen real estate more effectively than simply scaling both screens equally.

However, since the core provides a single stitched-together image to the frontend rather than two separate screen buffers, there is no built-in way in RetroArch to scale the two DS screens independently. To address this, we implemented this scaling behavior via a custom shader. Additionally, since the two screens are scaled differently, built-in shaders like `lcd3x` no longer work correctly. As a result, this shader also includes its own implementation of the lcd3x effect.

One might reasonably ask: why not just use a standalone emulator? The main reason is that I want to be able to load savestates (instant save/load) from where I last left off when launching a DS game. Among Android standalone emulators, only Drastic supports this via desktop shortcuts—but it isn’t practical to create shortcuts for an entire DS game library. Moreover, using frontends like ES-DE or Beacon makes this workaround impossible.

## Usage Guide

1. Place the contents of this project into the RetroArch shaders directory. It is recommended to create a new subfolder for these files.
2. In RetroArch, go to **Settings → Video** and disable **Integer Scaling**. Set **Aspect Ratio** to **Fullscreen**.
3. From the **Quick Menu → Independent Config**, select **Save Core Independent Config**.
4. In the core settings (e.g., melonDS or another DS core), go to **Quick Menu → Core Options → Screen** and set **Screen Layout** to **Left/Right**.
5. In the **Quick Menu → Shader Settings**, load the `nds_landscape_scale_lcd3x.glslp` preset.
6. Adjust the following shader parameters as needed:
   - `screen_left_gap`
   - `screen_middle_gap`（gap between two screens）
   - `top_screen_scale`
   - `bottom_screen_scale`
   
   The default values are optimized for 2400×1080 screens.
7. Save the shader preset via **Quick Menu → Shader Settings → Save Preset**.

Special thanks to Bilibili content creator **脑浆油条 (Naojiang Youtiao)** for technical consultation and support on this project.