export const THEME_ID = "echo-fantasy-theme";

// 播放条的左右边距（-6）与上下偏移（1）已固化为主题外观常量，
// 见 qml/FantasyPlayerBar.qml，不再作为可调设置暴露。
export const THEME_DEFAULTS = {
  preset: "midnight",
  shade: 24
};

const PRESETS = ["midnight", "violet", "ocean"];
const NUMBER_RANGES = {
  shade: [0, 60]
};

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
      shell: "#DDD6EC",
      main: "#EDE8F7",
      sidebar: "#F5F0FB",
      player: "#FCFBFF",
      card: "#FFFFFF",
      elevated: "#FFFFFF",
      text: "#161B30",
      secondaryText: "#505B77",
      border: "#D8D0EC",
      accent: "#5A6AD4"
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
    description: "午夜深蓝、安静克制的梦幻主题。纯色底景，零常驻开销。",
    type: "default",
    preview: "preview.png",
    light,
    dark,
    backgroundComponent: "qml/FantasyBackground.qml",
    sidebarComponent: "qml/FantasySidebar.qml",
    playerComponent: "qml/FantasyPlayerBar.qml",
    settingsComponent: "qml/FantasySettings.qml",
    defaults: Object.assign({}, THEME_DEFAULTS),
    validate
  });
  if (!theme) throw new Error(ctx.theme.errorMessage);

  // 不往 shell 布局里插入常驻 item（原本用于隐藏 sidebar 分隔线的
  // HideDivider）。实测：只要布局里多一个贡献 item，即使宽高 0、
  // visible=false、内部什么都不做，整窗在完全静止时也会持续重绘
  // （约 2~4 fps）；删掉它之后帧增量回到 0。
  // 梦幻主题的 sidebar 自带右侧阴影，那条 1px 分隔线在视觉上不可见。
}

export function deactivate() {}
