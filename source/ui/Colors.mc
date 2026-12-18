// Colors.mc
// Central color palette — edit values here, not in individual views.
//
// Sunlight readability: the Fenix 7 / vivoactive 3 MIP displays have only
// 64 colors (each channel 0x00, 0x55, 0xAA or 0xFF) and every other value is
// snapped to the nearest one. Mid grays such as 0x888888 or 0x333333 end up as
// dim 0xAAAAAA / 0x555555, which wash out on a sunny beach. The palette below
// uses only those exact levels: important data is pure white or a saturated
// color, secondary labels are 0xAAAAAA, and 0x555555 is reserved for
// decoration (dividers, idle dots).
import Toybox.Lang;

module AppColors {

    // ── Background ──────────────────────────────────────────────────
    const COLOR_BG    = 0x000000;

    // ── Neutrals ────────────────────────────────────────────────────
    const COLOR_WHITE      = 0xFFFFFF; // primary text and data
    const COLOR_GRAY       = 0xAAAAAA; // secondary labels
    const COLOR_GRAY_LIGHT = 0xAAAAAA; // hints, peek divider
    const COLOR_GRAY_PEEK  = 0xFFFFFF; // peek item label text
    const COLOR_GRAY_DIM   = 0xAAAAAA; // peek value text (AdjustServeView)
    const COLOR_DIVIDER    = 0x555555; // horizontal divider lines
    const COLOR_DOT_IDLE   = 0x555555; // inactive scroll-dot color

    // ── Accent ──────────────────────────────────────────────────────
    const COLOR_AMBER = 0xFFAA00;

    // ── Serve indicator ─────────────────────────────────────────────
    const COLOR_SERVE_IND = 0xFFFF00; // yellow dot / arrow

    // ── Team / score colors ─────────────────────────────────────────
    const COLOR_BLUE  = 0x00AAFF;
    const COLOR_GREEN = 0x00FF00;
    const COLOR_RED   = 0xFF0000;

    // ── Confirm / cancel (ConfirmCancelView) ────────────────────────
    const COLOR_CONFIRM = 0x00FF00;
    const COLOR_CANCEL  = 0xFF5555;

    // ── User-selectable team colors (Settings → Team Color A/B) ─────
    // -1 means "no color" (default rendering)
    const TEAM_COLOR_NONE   = -1;
    const TEAM_COLOR_RED    = 0xFF0000;
    const TEAM_COLOR_BLUE   = 0x00AAFF;
    const TEAM_COLOR_YELLOW = 0xFFFF00;
    const TEAM_COLOR_WHITE  = 0xFFFFFF;
    const TEAM_COLOR_GREEN  = 0x00FF00;
    const TEAM_COLOR_PINK   = 0xFF55AA;
    const TEAM_COLOR_PURPLE = 0xAA00FF;

    // Black or white, whichever reads better on the given background
    function textColorOn(bg as Number) as Number {
        var r = (bg >> 16) & 0xFF;
        var g = (bg >> 8) & 0xFF;
        var b = bg & 0xFF;
        var luma = r * 299 + g * 587 + b * 114; // 0 … 255000
        return (luma > 140000) ? COLOR_BG : COLOR_WHITE;
    }
}
