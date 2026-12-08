.pragma library

// 梦幻主题的唯一调色板。
// FantasyBackground / FantasySidebar / FantasyPlayerBar / FantasySettings
// 都从这里取色，改一处即可；配色只影响深色模式，浅色统一走 Theme。
var PRESETS = ["midnight", "violet", "ocean"];

var DARK = {
    background: { midnight: "#0B1324", violet: "#17102A", ocean: "#06121F" },
    sidebar: { midnight: "#1F2B49", violet: "#2A2044", ocean: "#173441" },
    player: { midnight: "#111C33", violet: "#1A142E", ocean: "#0E2733" },
    cardTop: { midnight: "#1B2A50", violet: "#2B2350", ocean: "#0C2C46" },
    cardBottom: { midnight: "#080E1C", violet: "#0E0A1E", ocean: "#06121F" },
    cardDot: { midnight: "#A9C6FF", violet: "#C9B6FF", ocean: "#8FE6E0" }
};

// 未知/缺省值一律回落到 midnight。
function preset(value) {
    return PRESETS.indexOf(value) >= 0 ? value : "midnight";
}

function _pick(map, value) {
    return map[preset(value)];
}

function background(value) {
    return _pick(DARK.background, value);
}

function sidebar(value) {
    return _pick(DARK.sidebar, value);
}

function player(value) {
    return _pick(DARK.player, value);
}

function cardTop(value) {
    return _pick(DARK.cardTop, value);
}

function cardBottom(value) {
    return _pick(DARK.cardBottom, value);
}

function cardDot(value) {
    return _pick(DARK.cardDot, value);
}
