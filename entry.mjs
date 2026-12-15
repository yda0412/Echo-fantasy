export const THEME_ID = "echo-fantasy-theme";

// 播放条的左右边距（-6）与上下偏移（1）已固化为主题外观常量，
// 见 qml/FantasyPlayerBar.qml，不再作为可调设置暴露。
export const THEME_DEFAULTS = {
  preset: "midnight",
  shade: 24
};

const PRESETS = ["midnight", "violet", "ocean"];
// 浅色模式下每套底景预设对应的浅色变体。宿主每次解析主题时会调用
// resolve(state)，把这里的 palette 合并到注册时的 light 配色上，
// 因此切换预设后主题中心、侧栏、底栏会一起换成同一色系。
const LIGHT_VARIANTS = {
  midnight: {
    shell: "#C7DAF3",
    main: "#EAF2FC",
    sidebar: "#DCE8FB",
    player: "#C9DCF6",
    border: "#B8CDEA"
  },
  violet: {
    shell: "#D4C9F1",
    main: "#F0ECFA",
    sidebar: "#E6DEFA",
    player: "#D4CAF5",
    border: "#C7BBE7"
  },
  ocean: {
    shell: "#C9EDF1",
    main: "#E7F7F9",
    sidebar: "#D8F3F6",
    player: "#C0EDF2",
    border: "#B5E0E3"
  }
};
const NUMBER_RANGES = {
  shade: [0, 60]
};

let playGlow = null;

function validate(values) {
  if (!values || typeof values !== "object" || Array.isArray(values))
    return { errors: ["设置必须是 JSON 对象"] };
  const errors = [];
  for (const [key, range] of Object.entries(NUMBER_RANGES)) {
    if (values[key] === undefined) continue;
    const value = values[key];
    if (typeof value !== "number" || !Number.isFinite(value) || value < range[0] || value > range[1])
      errors.push(`${key} 必须是 ${range[0]}..${range[1]} 之间的数字`);
  }
  if (values.preset !== undefined && !PRESETS.includes(values.preset))
    errors.push("preset 必须是 midnight、violet 或 ocean");

  return errors.length === 0 ? true : { errors };
}

// 宿主会把当前浅色/深色、设置值一起传进来；只在浅色时按预设覆写配色。
export function resolve(state) {
  if (!state || state.dark)
    return {};
  const settings = state.settings && typeof state.settings === "object" ? state.settings : {};
  const preset = PRESETS.includes(settings.preset) ? settings.preset : "midnight";
  return { palette: LIGHT_VARIANTS[preset] };
}

export function activate(ctx) {
  const dark = {
    palette: {
      shell: "#090F1E",
      main: "#0B1324",
      sidebar: "#1F2B49",
      player: "#111C33",
      card: "#1E2A48",
      elevated: "#2A3A5E",
      text: "#EEF3FF",
      secondaryText: "#9AAAD0",
      border: "#232A45",
      accent: "#A9C6FF"
    },
    surface: {
      shell: 1,
      main: 0,
      sidebar: 1,
      player: 1,
      card: 0.28,
      elevated: 0.42,
      floating: 0.72,
      dialog: 0.82
    },
    material: {
      windowFrosted: true,
      floatingFrosted: true,
      blurSigma: 34,
      backdropFillOpacity: 0.18
    }
  };

  const light = {
    palette: {
      shell: "#C7DAF3",
      main: "#EAF2FC",
      sidebar: "#DCE8FB",
      player: "#C9DCF6",
      card: "#FFFFFF",
      elevated: "#FFFFFF",
      text: "#152238",
      secondaryText: "#4F607C",
      border: "#B8CDEA",
      accent: "#2B66D6"
    },
    surface: {
      shell: 1,
      main: 0.18,
      sidebar: 1,
      player: 1,
      card: 0.30,
      elevated: 0.45,
      floating: 0.72,
      dialog: 0.86
    },
    material: {
      windowFrosted: true,
      floatingFrosted: true,
      blurSigma: 32,
      backdropFillOpacity: 0.2
    }
  };

  const theme = ctx.theme.registerTheme({
    id: THEME_ID,
    title: "梦幻",
    description: "午夜、紫雾、深海三套配色；浅色按同一底景转浅。星空底景，零常驻开销。",
    type: "default",
    preview: "preview.png",
    light,
    dark,
    backgroundComponent: "qml/FantasyBackground.qml",
    sidebarComponent: "qml/FantasySidebar.qml",
    playerComponent: "qml/FantasyPlayerBar.qml",
    settingsComponent: "qml/FantasySettings.qml",
    defaults: Object.assign({}, THEME_DEFAULTS),
    validate,
    resolve
  });
  if (!theme) throw new Error(ctx.theme.errorMessage);

  // 不往 shell 布局里插入常驻 item（原本用于隐藏 sidebar 分隔线的
  // HideDivider）。实测：只要布局里多一个贡献 item，即使宽高 0、
  // visible=false、内部什么都不做，整窗在完全静止时也会持续重绘
  // （约 2~4 fps）；删掉它之后帧增量回到 0。
  // 梦幻主题的 sidebar 自带右侧阴影，那条 1px 分隔线在视觉上不可见。

  // 播放键悬停光晕：按公开区域选择器插入到播放条播放键的 background 层，
  // 主界面和播放页底部的两个播放键都会匹配到，但不参与任何布局。
  try {
    if (ctx.ui && ctx.ui.parts && ctx.ui.parts.contribute) {
      playGlow = ctx.ui.parts.contribute(
        "playerbar-play-glow",
        { role: "control.iconButton", key: "playerbar-action-play-toggle" },
        {
          operation: "insert",
          position: "background",
          component: "qml/PlayGlow.qml"
        }
      );
    }
  } catch (error) {
    console.log("[fantasy] play glow failed", String(error));
  }
}

export function deactivate() {
  if (playGlow && playGlow.dispose) {
    playGlow.dispose();
    playGlow = null;
  }
}
