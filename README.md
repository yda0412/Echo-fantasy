# 梦幻 · Echo Fantasy

一款为 **ECHO Next** 制作的梦幻主题皮肤：深色是安静的星空夜色，浅色沿用同一底景配色并转浅——午夜浅蓝、紫雾浅紫、深海浅青。浅色下不透明的圆角侧栏与纯色播放条使用对应的浅色，底栏比侧栏再深一档。

![预览](preview.png)

![界面](screenshot.png)

## 特性

- **星空底景**：深色三套配色各一张静态星空图，浅色各一张对应的浅色晨曦图；没有逐帧动画，空闲时窗口完全不重绘。
- **三套配色**：午夜（默认）、紫雾、深海，一键切换；浅色模式跟随同一预设转成浅蓝 / 浅紫 / 浅青。
- **浅色随预设**：午夜侧栏 `#DCE8FB` / 底栏 `#C9DCF6`，紫雾 `#E6DEFA` / `#D4CAF5`，深海 `#D8F3F6` / `#C0EDF2`；底栏比侧栏略深，主区、边框也换成同色系。
- **不透明侧栏**：深色为独立的深蓝面板，浅色为对应预设的浅色面板；左侧贴边，右上为 40px 圆角。
- **纯色播放条**：全宽纯色、不透明，上方圆角、右下直角；浅色下使用同一预设的浅色并比侧栏再深一档。
- **零常驻开销**：没有任何常驻定时器或动画，实测空闲 CPU 约 2.7%（单核），与内建皮肤持平。
- **原生控件**：沿用 ECHO 的排版、圆角与字体体系，不破坏任何原生交互。
- **播放键悬停光晕**：鼠标移到播放条的播放键上时，键后亮起一圈柔光；只改这一处装饰，点击与按压反馈保持宿主原样。

## 安装

要求 ECHO Next `>= 0.1.9`。

### 方式一：导入插件包

在 ECHO 的「插件」页面导入 `echo-fantasy-theme-1.6.0.echomod`，按提示启用。

### 方式二：开发目录

把本目录复制到：

```text
%LOCALAPPDATA%\hoowhoami\EchoMusicNext\plugins\echo-fantasy-theme
```

重启 ECHO，在「主题中心」选择「梦幻」。

## 使用

打开「主题中心」→ 在「梦幻」卡片上点击齿轮，即可调整：

| 选项 | 说明 |
| --- | --- |
| 夜色底景 | 午夜 `#0B1324` / 紫雾 `#17102A` / 深海 `#06121F`；浅色跟随预设取对应的浅蓝 / 浅紫 / 浅青（强调色仍为 `#2B66D6`） |
| 夜色浓度 | 0–60%，把底色再压暗一层 |

播放条的左右边距（-6px）与上下偏移（1px）是主题固定的外观，不提供调节项。

## 播放页

播放页及其背景全部由 ECHO 自己绘制，主题只改配色，不动页内任何元素。主题保持
`windowFrosted: true`，因此播放页拿到的是宿主默认的窗口毛玻璃外观。

播放页底部的控制条不绘制底栏背景，按钮直接浮在页面背景上，与原版一致；主界面
的圆角播放条保持不变。

## 目录结构

```text
echo-fantasy-theme/
├─ manifest.json              # echomod 清单
├─ entry.mjs                  # 主题注册与默认值
├─ icon.svg                   # 新月图标
├─ preview.png                # 主题封面：星空 + 弯月 + 应用窗口
├─ screenshot.png             # 界面截图
├─ qml/
│  ├─ Palette.js              # 深色调色板与底图文件名
│  ├─ FantasyBackground.qml   # 星空底景（底图 + 兜底色 + 压暗 + 侧栏阴影）
│  ├─ FantasySidebar.qml      # 不透明圆角侧栏
│  ├─ FantasyPlayerBar.qml    # 上方圆角的纯色播放条
│  ├─ FantasySettings.qml     # 主题设置面板
│  └─ PlayGlow.qml            # 播放键悬停光晕（ui.parts 装饰层）
└─ assets/                    # 6 张底图（3 深 3 浅）+ 4 张阴影贴图 + 2 张播放键光晕图
```

## 开发

- 主题包格式：`echomod`，`kind: qml-js`，清单见 `manifest.json`。
- 深色配色改 `qml/Palette.js`，浅色配色和预设对应关系改 `entry.mjs` 里的 `light`、`LIGHT_VARIANTS` 与 `resolve()`；改底景只改 `qml/FantasyBackground.qml` 和 `assets/`。
- 修改 `qml/` 或 `entry.mjs` 后，把文件同步到插件目录并重启 ECHO。
- QML 报错会写入 `%LOCALAPPDATA%\hoowhoami\EchoMusicNext\logs\`。
- 不要在 `entry.mjs` 里用 `ctx.ui.parts.contribute()` 往 shell 布局插常驻 item：实测只要布局里多一个贡献 item，即使 0×0、`visible: false`，整窗在完全静止时也会持续重绘（约 2–5 fps）。
- 播放键光晕用的是 `ui.parts.contribute(..., { position: "background" })`，只做按钮背后的装饰，不参与布局，因此不走上面那条布局限制。

## 打包

在项目根目录执行（保持文件位于压缩包根部，不要多一层目录）：

```powershell
Compress-Archive -Path .\manifest.json,.\entry.mjs,.\icon.svg,.\preview.png,.\screenshot.png,.\README.md,.\LICENSE,.\qml,.\assets `
  -DestinationPath .\dist\echo-fantasy-theme-1.6.0.zip -Force
Move-Item .\dist\echo-fantasy-theme-1.6.0.zip .\dist\echo-fantasy-theme-1.6.0.echomod -Force
```

> `Compress-Archive` 只认 `.zip` 后缀，所以先压成 zip 再改名；务必确认压缩包根部直接是 `manifest.json`，不要再套一层目录。

## 许可

MIT · 作者：尹东安
