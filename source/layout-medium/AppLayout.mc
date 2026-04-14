// AppLayout.mc — medium layout constants for 390px round displays
// Covers: vivoactive5 (390×390), epix2pro42mm (390×390)
// Scale factor: 390/240 = 1.625 from base
module AppLayout {

    // ── MatchView ──────────────────────────────────────────────────────────
    const MATCH_SET_LABEL_Y        = 13;
    const MATCH_TIME_Y             = 49;
    const MATCH_PIPS_Y             = 104;
    const MATCH_PIPS_SPACING       = 29;
    const MATCH_PIPS_R             = 11;

    const MATCH_SCORE_BOX_L_X      = -146;
    const MATCH_SCORE_BOX_R_X      = 26;
    const MATCH_SCORE_BOX_Y_PAD    = 8;
    const MATCH_SCORE_BOX_W        = 120;
    const MATCH_SCORE_BOX_H        = 130;
    const MATCH_SCORE_BOX_RADIUS   = 6;

    const MATCH_SCORE_TEXT_L_X     = -85;
    const MATCH_SCORE_TEXT_R_X     = 85;
    const MATCH_SCORE_TEXT_Y_PAD   = 6;
    const MATCH_SCORE_COLON_Y_PAD  = 42;

    const MATCH_SCORE_LABEL_L_X    = -81;
    const MATCH_SCORE_LABEL_R_X    = 89;
    const MATCH_SCORE_LABEL_Y_PAD  = 154;

    const MATCH_PLAYER_NUM_X       = 36;
    const MATCH_PLAYER_NUM_TOP     = -49;
    const MATCH_PLAYER_NUM_BOT     = 140;

    const MATCH_ARC_INSET          = 16;

    const MATCH_CHANGE_SIDE_CY     = -65;

    const MATCH_HR_TEXT_X          = 16;
    const MATCH_HR_Y_FROM_BOT      = 75;
    const MATCH_HR_ICON_X          = -89;
    const MATCH_HR_ICON_Y_FROM_BOT = 62;

    const MATCH_BANNER_Y_FROM_BOT  = 89;

    // ── Settings / AdjustServe shared peek layout ──────────────────────────
    const MENU_PEEK_LINE_Y         = 273;
    const MENU_PEEK_LABEL_Y        = 279;
    const MENU_PEEK_VALUE_Y        = 309;

    // ── SettingsView ───────────────────────────────────────────────────────
    const SETTINGS_LABEL_Y         = 140;
    const SETTINGS_VALUE_Y         = 185;
    const SETTINGS_ACTION_Y        = 162;  // midpoint for single-line action items (Start/Quit)
    const SETTINGS_INDICATOR_H     = 101;

    // ── AdjustServeView ────────────────────────────────────────────────────
    const ADJUST_TITLE_Y           = 33;
    const ADJUST_LINE_Y            = 68;
    const ADJUST_LABEL_Y           = 146;
    const ADJUST_VALUE_Y           = 192;
    const ADJUST_INDICATOR_H       = 85;

    // ── ConfirmCancelView ──────────────────────────────────────────────────
    const CONFIRM_ICON_FROM_RIGHT  = 98;
    const CONFIRM_ICON_Y           = 65;
    const CONFIRM_TEXT_FROM_RIGHT  = 114;
    const CONFIRM_TEXT_Y           = 60;
    const CONFIRM_Q1_CY            = -49;
    const CONFIRM_Q2_CY            = 0;
    const CANCEL_ICON_X            = 26;
    const CANCEL_ICON_FROM_BOT     = 114;
    const CANCEL_TEXT_X            = 58;
    const CANCEL_TEXT_FROM_BOT     = 117;

    // ── SplashView ─────────────────────────────────────────────────────────
    const SPLASH_LOGO_CX           = -41;
    const SPLASH_LOGO_CY           = -138;
    const SPLASH_NAME_CY           = -49;
    const SPLASH_TAGLINE_CY        = 15;
    const SPLASH_VERSION_CY        = 75;
    const SPLASH_AUTHOR_FROM_BOT   = 73;

    // ── SummaryView ────────────────────────────────────────────────────────
    const SUMMARY_RESULT_Y         = 16;
    const SUMMARY_SCORE_OFFSET     = 33;
    const SUMMARY_DASH_Y_FEW       = 41;
    const SUMMARY_DASH_Y_MANY      = 28;
    const SUMMARY_SETS_FEW_Y       = 138;
    const SUMMARY_SETS_MANY_Y      = 106;
    const SUMMARY_TIME_AREA_H      = 65;
    const SUMMARY_ROW_H_MAX        = 39;
    const SUMMARY_ROW_H_MIN        = 26;
    const SUMMARY_LINE_X           = 33;
    const SUMMARY_DIVIDER_FROM_BOT = 98;
    const SUMMARY_TIME_FROM_BOT    = 88;

    // ── StatsView ──────────────────────────────────────────────────────────
    const STATS_TITLE_Y            = 23;
    const STATS_FOOTER_FROM_BOT    = 65;
    const STATS_LINE_X             = 33;
    const STATS_TITLE_LINE_PAD     = 33;
    const STATS_TITLE_STEP         = 42;
    const STATS_SCORE_STEP         = 46;
    const STATS_SET_ROW_FEW        = 46;
    const STATS_SET_ROW_MANY       = 29;
    const STATS_DIVIDER_PAD        = 3;
    const STATS_DIVIDER_STEP       = 20;
    const STATS_TIME_OFFSET        = 16;
    const STATS_TIME_STEP          = 26;

    // ── SensorPageHelper ───────────────────────────────────────────────────
    const SENSOR_ICON_CX           = -8;
    const SENSOR_ICON_CY           = -130;
    const SENSOR_LABEL_CY          = -94;
    const SENSOR_VALUE_CY          = -49;
    const SENSOR_UNIT_CY           = 85;
}
