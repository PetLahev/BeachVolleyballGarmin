// AppLayout.mc — large layout constants for 416px round displays
// Covers: epix2 (416×416), epix2pro47mm (416×416), epix2pro51mm (454×454)
// Scale factor: 416/240 = 1.73 from base
module AppLayout {

    // ── MatchView ──────────────────────────────────────────────────────────
    const MATCH_SET_LABEL_Y        = 14;
    const MATCH_TIME_Y             = 52;
    const MATCH_PIPS_Y             = 111;
    const MATCH_PIPS_SPACING       = 31;
    const MATCH_PIPS_R             = 12;

    const MATCH_SCORE_BOX_L_X      = -156;
    const MATCH_SCORE_BOX_R_X      = 28;
    const MATCH_SCORE_BOX_Y_PAD    = 9;
    const MATCH_SCORE_BOX_W        = 128;
    const MATCH_SCORE_BOX_H        = 139;
    const MATCH_SCORE_BOX_RADIUS   = 7;

    const MATCH_SCORE_TEXT_L_X     = -90;
    const MATCH_SCORE_TEXT_R_X     = 90;
    const MATCH_SCORE_TEXT_Y_PAD   = 7;
    const MATCH_SCORE_COLON_Y_PAD  = 45;

    const MATCH_SCORE_LABEL_L_X    = -87;
    const MATCH_SCORE_LABEL_R_X    = 95;
    const MATCH_SCORE_LABEL_Y_PAD  = 165;

    const MATCH_PLAYER_NUM_X       = 38;
    const MATCH_PLAYER_NUM_TOP     = -52;
    const MATCH_PLAYER_NUM_BOT     = 149;

    const MATCH_ARC_INSET          = 17;

    const MATCH_CHANGE_SIDE_CY     = -69;

    const MATCH_HR_TEXT_X          = 17;
    const MATCH_HR_Y_FROM_BOT      = 80;
    const MATCH_HR_ICON_X          = -95;
    const MATCH_HR_ICON_Y_FROM_BOT = 66;

    const MATCH_BANNER_Y_FROM_BOT  = 95;

    // ── Settings / AdjustServe shared peek layout ──────────────────────────
    const MENU_PEEK_LINE_Y         = 291;
    const MENU_PEEK_LABEL_Y        = 298;
    const MENU_PEEK_VALUE_Y        = 329;

    // ── SettingsView ───────────────────────────────────────────────────────
    const SETTINGS_LABEL_Y         = 149;
    const SETTINGS_VALUE_Y         = 198;
    const SETTINGS_ACTION_Y        = 173;  // midpoint for single-line action items (Start/Quit)
    const SETTINGS_INDICATOR_H     = 108;

    // ── AdjustServeView ────────────────────────────────────────────────────
    const ADJUST_TITLE_Y           = 35;
    const ADJUST_LINE_Y            = 73;
    const ADJUST_LABEL_Y           = 156;
    const ADJUST_VALUE_Y           = 205;
    const ADJUST_INDICATOR_H       = 90;

    // ── ConfirmCancelView ──────────────────────────────────────────────────
    const CONFIRM_ICON_FROM_RIGHT  = 104;
    const CONFIRM_ICON_Y           = 69;
    const CONFIRM_TEXT_FROM_RIGHT  = 121;
    const CONFIRM_TEXT_Y           = 64;
    const CONFIRM_Q1_CY            = -52;
    const CONFIRM_Q2_CY            = 0;
    const CANCEL_ICON_X            = 26;
    const CANCEL_ICON_FROM_BOT     = 121;
    const CANCEL_TEXT_X            = 58;
    const CANCEL_TEXT_FROM_BOT     = 125;

    // ── SplashView ─────────────────────────────────────────────────────────
    const SPLASH_LOGO_CX           = -43;
    const SPLASH_LOGO_CY           = -147;
    const SPLASH_NAME_CY           = -52;
    const SPLASH_TAGLINE_CY        = 16;
    const SPLASH_VERSION_CY        = 80;
    const SPLASH_AUTHOR_FROM_BOT   = 78;

    // ── SummaryView ────────────────────────────────────────────────────────
    const SUMMARY_RESULT_Y         = 17;
    const SUMMARY_SCORE_OFFSET     = 35;
    const SUMMARY_DASH_Y_FEW       = 43;
    const SUMMARY_DASH_Y_MANY      = 29;
    const SUMMARY_SETS_FEW_Y       = 147;
    const SUMMARY_SETS_MANY_Y      = 113;
    const SUMMARY_TIME_AREA_H      = 69;
    const SUMMARY_ROW_H_MAX        = 42;
    const SUMMARY_ROW_H_MIN        = 28;
    const SUMMARY_LINE_X           = 35;
    const SUMMARY_DIVIDER_FROM_BOT = 104;
    const SUMMARY_TIME_FROM_BOT    = 94;

    // ── StatsView ──────────────────────────────────────────────────────────
    const STATS_TITLE_Y            = 24;
    const STATS_FOOTER_FROM_BOT    = 69;
    const STATS_LINE_X             = 35;
    const STATS_TITLE_LINE_PAD     = 35;
    const STATS_TITLE_STEP         = 45;
    const STATS_SCORE_STEP         = 49;
    const STATS_SET_ROW_FEW        = 49;
    const STATS_SET_ROW_MANY       = 31;
    const STATS_DIVIDER_PAD        = 3;
    const STATS_DIVIDER_STEP       = 21;
    const STATS_TIME_OFFSET        = 17;
    const STATS_TIME_STEP          = 28;

    // ── SensorPageHelper ───────────────────────────────────────────────────
    const SENSOR_ICON_CX           = -8;
    const SENSOR_ICON_CY           = -139;
    const SENSOR_LABEL_CY          = -101;
    const SENSOR_VALUE_CY          = -52;
    const SENSOR_UNIT_CY           = 90;
}
