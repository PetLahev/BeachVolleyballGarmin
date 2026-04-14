// AppLayout.mc — base layout constants for 240px round displays
// Covers: fenix7s (240), fenix7 (260), fenix7x (280), vivoactive3* (240)
module AppLayout {

    // ── MatchView ──────────────────────────────────────────────────────────
    const MATCH_SET_LABEL_Y        = 8;
    const MATCH_TIME_Y             = 30;
    const MATCH_PIPS_Y             = 64;
    const MATCH_PIPS_SPACING       = 18;
    const MATCH_PIPS_R             = 7;

    // Score boxes — offsets from cx
    const MATCH_SCORE_BOX_L_X      = -90;   // cx + this = left box origin x
    const MATCH_SCORE_BOX_R_X      = 16;    // cx + this = right box origin x
    const MATCH_SCORE_BOX_Y_PAD    = 5;     // score_y + this
    const MATCH_SCORE_BOX_W        = 74;
    const MATCH_SCORE_BOX_H        = 80;
    const MATCH_SCORE_BOX_RADIUS   = 4;

    // Score text — offsets from cx
    const MATCH_SCORE_TEXT_L_X     = -52;
    const MATCH_SCORE_TEXT_R_X     = 52;
    const MATCH_SCORE_TEXT_Y_PAD   = 4;     // score_y + this
    const MATCH_SCORE_COLON_Y_PAD  = 26;    // score_y + this

    // Team labels below score — offsets from cx
    const MATCH_SCORE_LABEL_L_X    = -50;
    const MATCH_SCORE_LABEL_R_X    = 55;
    const MATCH_SCORE_LABEL_Y_PAD  = 95;    // score_y + this

    // Serving player number — from screen edge / score_y
    const MATCH_PLAYER_NUM_X       = 22;    // from left/right edge
    const MATCH_PLAYER_NUM_TOP     = -30;   // score_y + this (player 1)
    const MATCH_PLAYER_NUM_BOT     = 86;    // score_y + this (player 2)

    // Serve arc
    const MATCH_ARC_INSET          = 10;    // arc radius = cx - this

    // Change sides icon
    const MATCH_CHANGE_SIDE_CY     = -40;   // cy + this

    // Heart rate — from cx / bottom of screen
    const MATCH_HR_TEXT_X          = 10;    // cx + this
    const MATCH_HR_Y_FROM_BOT      = 46;    // h - this
    const MATCH_HR_ICON_X          = -55;   // cx + this
    const MATCH_HR_ICON_Y_FROM_BOT = 38;    // h - this

    // Set-end banner
    const MATCH_BANNER_Y_FROM_BOT  = 55;    // h - this

    // ── Settings / AdjustServe shared peek layout ──────────────────────────
    const MENU_PEEK_LINE_Y         = 168;
    const MENU_PEEK_LABEL_Y        = 172;
    const MENU_PEEK_VALUE_Y        = 190;

    // ── SettingsView ───────────────────────────────────────────────────────
    const SETTINGS_LABEL_Y         = 86;
    const SETTINGS_VALUE_Y         = 114;
    const SETTINGS_ACTION_Y        = 100;  // midpoint for single-line action items (Start/Quit)
    const SETTINGS_INDICATOR_H     = 62;

    // ── AdjustServeView ────────────────────────────────────────────────────
    const ADJUST_TITLE_Y           = 20;
    const ADJUST_LINE_Y            = 42;
    const ADJUST_LABEL_Y           = 90;
    const ADJUST_VALUE_Y           = 118;
    const ADJUST_INDICATOR_H       = 52;

    // ── ConfirmCancelView ──────────────────────────────────────────────────
    const CONFIRM_ICON_FROM_RIGHT  = 60;    // w - this
    const CONFIRM_ICON_Y           = 40;
    const CONFIRM_TEXT_FROM_RIGHT  = 70;    // w - this
    const CONFIRM_TEXT_Y           = 37;
    const CONFIRM_Q1_CY            = -30;   // cy + this
    const CONFIRM_Q2_CY            = 0;     // cy + this
    const CANCEL_ICON_X            = 26;
    const CANCEL_ICON_FROM_BOT     = 70;    // h - this
    const CANCEL_TEXT_X            = 58;
    const CANCEL_TEXT_FROM_BOT     = 72;    // h - this

    // ── SplashView ─────────────────────────────────────────────────────────
    const SPLASH_LOGO_CX           = -25;   // cx + this
    const SPLASH_LOGO_CY           = -85;   // cy + this
    const SPLASH_NAME_CY           = -30;   // cy + this
    const SPLASH_TAGLINE_CY        = 9;     // cy + this
    const SPLASH_VERSION_CY        = 46;    // cy + this
    const SPLASH_AUTHOR_FROM_BOT   = 45;    // h - this

    // ── SummaryView ────────────────────────────────────────────────────────
    const SUMMARY_RESULT_Y         = 10;
    const SUMMARY_SCORE_OFFSET     = 20;    // cx ± this for A/B score digits
    const SUMMARY_DASH_Y_FEW       = 25;    // resultY + this for "-" (≤3 sets)
    const SUMMARY_DASH_Y_MANY      = 17;    // resultY + this for "-" (>3 sets)
    const SUMMARY_SETS_FEW_Y       = 85;    // setsCount <= 3
    const SUMMARY_SETS_MANY_Y      = 65;    // setsCount > 3
    const SUMMARY_TIME_AREA_H      = 40;    // reserved bottom area for time row
    const SUMMARY_ROW_H_MAX        = 24;    // set-row height upper clamp
    const SUMMARY_ROW_H_MIN        = 16;    // set-row height lower clamp
    const SUMMARY_LINE_X           = 20;    // left/right inset for divider line
    const SUMMARY_DIVIDER_FROM_BOT = 60;    // h - this
    const SUMMARY_TIME_FROM_BOT    = 54;    // h - this

    // ── StatsView ──────────────────────────────────────────────────────────
    const STATS_TITLE_Y            = 14;
    const STATS_FOOTER_FROM_BOT    = 40;    // h - this
    const STATS_LINE_X             = 20;    // left/right inset for horizontal lines
    const STATS_TITLE_LINE_PAD     = 20;    // y offset of underline below title text
    const STATS_TITLE_STEP         = 26;    // y advance after title + underline
    const STATS_SCORE_STEP         = 28;    // y advance after current-set score row
    const STATS_SET_ROW_FEW        = 28;    // y per set-history row (≤3 sets)
    const STATS_SET_ROW_MANY       = 18;    // y per set-history row (>3 sets)
    const STATS_DIVIDER_PAD        = 2;     // extra y below last set row for divider line
    const STATS_DIVIDER_STEP       = 12;    // y advance after divider
    const STATS_TIME_OFFSET        = 10;    // cx ± this for label / value columns
    const STATS_TIME_STEP          = 16;    // y advance between time rows

    // ── SensorPageHelper ───────────────────────────────────────────────────
    const SENSOR_ICON_CX           = -8;    // cx + this (centers 16px icon)
    const SENSOR_ICON_CY           = -80;   // cy + this
    const SENSOR_LABEL_CY          = -58;   // cy + this
    const SENSOR_VALUE_CY          = -30;   // cy + this
    const SENSOR_UNIT_CY           = 52;    // cy + this
}
