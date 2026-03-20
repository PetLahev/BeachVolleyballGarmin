// Colors.mc
// Central color palette — edit values here, not in individual views.
module AppColors {

    // ── Background ──────────────────────────────────────────────────
    const COLOR_BG    = 0x000000;

    // ── Neutrals ────────────────────────────────────────────────────
    const COLOR_WHITE      = 0xFFFFFF;
    const COLOR_GRAY       = 0x888888; // medium gray
    const COLOR_GRAY_LIGHT = 0xAAAAAA; // lighter gray (peek divider / summary labels)
    const COLOR_GRAY_PEEK  = 0xCCCCCC; // very light — peek item label text
    const COLOR_GRAY_DIM   = 0x555555; // dimmed peek value text (AdjustServeView)
    const COLOR_DIVIDER    = 0x333333; // dark horizontal divider lines
    const COLOR_DOT_IDLE   = 0x444444; // inactive scroll-dot color

    // ── Accent ──────────────────────────────────────────────────────
    const COLOR_AMBER = 0xFFBB00;
   
    // ── Serve indicator ─────────────────────────────────────────────
    const COLOR_SERVE_IND = 0xFFFF00; // yellow dot / arrow

    // ── Team / score colors ─────────────────────────────────────────
    const COLOR_BLUE = 0x3399FF;
    const COLOR_GREEN = 0x00FF00;
    const COLOR_RED = 0xFF0000;

    // ── Confirm / cancel (EndMatchConfirmView) ───────────────────────
    const COLOR_CONFIRM = 0x00CC00;
    const COLOR_CANCEL  = 0xFF3333;

    // ── User-selectable team colors (Settings → Team Color A/B) ─────
    // -1 means "no color" (default rendering)
    const TEAM_COLOR_NONE   = -1;
    const TEAM_COLOR_RED    = 0xFF0000;
    const TEAM_COLOR_BLUE   = 0x3399FF;
    const TEAM_COLOR_YELLOW = 0xFFFF00;
    const TEAM_COLOR_WHITE  = 0xFFFFFF;    
    const TEAM_COLOR_GREEN  = 0x00FF00;
    const TEAM_COLOR_PINK   = 0xFF69B4;
    const TEAM_COLOR_PURPLE = 0x9900CC;
}
