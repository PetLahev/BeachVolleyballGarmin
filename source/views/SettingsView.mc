// SettingsView.mc
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;
import Toybox.System;

// ── Settings items ─────────────────────────────────────────────────────────
enum SettingItem {
    SETTING_PRESET          = 0,
    SETTING_START           = 1,
    SETTING_FIRST_SERVE     = 2,
    SETTING_FIRST_SERVER_A  = 3,
    SETTING_COLOR_A         = 4,
    SETTING_FIRST_SERVER_B  = 5,
    SETTING_COLOR_B         = 6,
    SETTING_MAX_SETS        = 7,
    SETTING_POINTS_TO_WIN   = 8,
    SETTING_LAST_SET_POINTS = 9,
    SETTING_WIN_BY_TWO      = 10,
    SETTING_CHANGE_SIDE_EVR = 11,
    SETTING_CHANGE_SIDE_TIE = 12,
    SETTING_CHANGE_SIDE_SET = 13,
    SETTING_GPS             = 14,
    SETTING_VIBRATION       = 15,
    SETTING_QUIT            = 16,
    SETTING_COUNT           = 17
}

class SettingsView extends WatchUi.View {

    private var _ctrl as MatchController;
    private var _selectedItem as Number = 0;
    private var _currentPreset as Number = PRESET_BEACH; // default to beach

    // Layout constants
    private const ITEM_H      = 38;  // height per item (2 rows)
    private const ITEM_MARGIN = 4;   // gap between items
    private const START_Y     = 10;  // first item Y
    private const LINE_W      = 4;   // active indicator line width

    function initialize(ctrl as MatchController) {
        View.initialize();
        _ctrl = ctrl;
        // Apply beach preset by default on first load
        if (!ctrl.matchStarted) {
            MatchPresets.applyPreset(PRESET_BEACH, _ctrl.config);
        }
    }

    function onLayout(dc as Graphics.Dc) as Void { }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(AppColors.COLOR_BG, AppColors.COLOR_BG);
        dc.clear();

        var w  = dc.getWidth();
        var h  = dc.getHeight();
        var cx = w / 2;
        var cfg = _ctrl.config;
        var items = _buildItems(cfg);

        // ── Current item (large, centered) ────────────────────────────
        var item = items[_selectedItem];
        var lineX = 20;
        var textX = 32;
        var labelY = AppLayout.SETTINGS_LABEL_Y;
        var valueY = AppLayout.SETTINGS_VALUE_Y;

        // Amber vertical line
        dc.setColor(AppColors.COLOR_AMBER, AppColors.COLOR_BG);
        dc.fillRectangle(lineX, labelY, LINE_W, AppLayout.SETTINGS_INDICATOR_H);

        // Label
        var labelColor = AppColors.COLOR_WHITE;
        if (_selectedItem == SETTING_START) {
            labelColor = AppColors.COLOR_GREEN;
            dc.setColor(labelColor, AppColors.COLOR_BG);
            dc.drawText(textX, AppLayout.SETTINGS_ACTION_Y, Graphics.FONT_SMALL, item[0], Graphics.TEXT_JUSTIFY_LEFT);
        }
        else if (_selectedItem == SETTING_QUIT) {
             labelColor = AppColors.COLOR_RED;
             dc.setColor(labelColor, AppColors.COLOR_BG);
             dc.drawText(textX, AppLayout.SETTINGS_ACTION_Y, Graphics.FONT_SMALL, item[0], Graphics.TEXT_JUSTIFY_LEFT);
        }
        else {
            dc.setColor(labelColor, AppColors.COLOR_BG);
            dc.drawText(textX, labelY, Graphics.FONT_TINY, item[0], Graphics.TEXT_JUSTIFY_LEFT);
        }

        // Value
        dc.setColor(AppColors.COLOR_AMBER, AppColors.COLOR_BG);
        dc.drawText(textX, valueY, Graphics.FONT_SMALL, item[1], Graphics.TEXT_JUSTIFY_LEFT);

        // ── Peek of next item at bottom ────────────────────────────────
        if (_selectedItem < SETTING_COUNT - 1) {
            var nextItem = items[_selectedItem + 1];
            dc.setColor(AppColors.COLOR_GRAY_LIGHT, AppColors.COLOR_BG);
            dc.drawLine(textX, AppLayout.MENU_PEEK_LINE_Y, w - 20, AppLayout.MENU_PEEK_LINE_Y);
            dc.setColor(AppColors.COLOR_GRAY_PEEK, AppColors.COLOR_BG);
            dc.drawText(textX, AppLayout.MENU_PEEK_LABEL_Y, Graphics.FONT_TINY, nextItem[0], Graphics.TEXT_JUSTIFY_LEFT);
            if (nextItem[1].length() > 0) {
                dc.setColor(AppColors.COLOR_GRAY, AppColors.COLOR_BG);
                dc.drawText(textX, AppLayout.MENU_PEEK_VALUE_Y, Graphics.FONT_XTINY, nextItem[1], Graphics.TEXT_JUSTIFY_LEFT);
            }
        }

        // ── Scroll dots ────────────────────────────────────────────────
        _drawScrollDots(dc, cx, h - 8);
    }

    // Returns array of [label, value] pairs for each setting
    private function _buildItems(cfg as MatchConfig) as Array {
        return [
            [WatchUi.loadResource(Rez.Strings.PresetString) as String, MatchPresets.presetName(_currentPreset)],
            [WatchUi.loadResource(Rez.Strings.StartMatch) as String, ""],
            [WatchUi.loadResource(Rez.Strings.TeamFirstServe) as String,  cfg.firstServeTeam == 1 ? WatchUi.loadResource(Rez.Strings.TeamA) as String : WatchUi.loadResource(Rez.Strings.TeamB) as String],
            [WatchUi.loadResource(Rez.Strings.TeamAPlayerStarts) as String, WatchUi.loadResource(Rez.Strings.PlayerString) as String + " " + cfg.firstServerA.toString()],
            [WatchUi.loadResource(Rez.Strings.TeamAColorText) as String, _colorName(cfg.teamColorA)],
            [WatchUi.loadResource(Rez.Strings.TeamBPlayerStarts) as String, WatchUi.loadResource(Rez.Strings.PlayerString) as String + " " + cfg.firstServerB.toString()],
            [WatchUi.loadResource(Rez.Strings.TeamBColorText) as String, _colorName(cfg.teamColorB)],
            [WatchUi.loadResource(Rez.Strings.NumberOfSets) as String,  cfg.maxSets.toString()],
            [WatchUi.loadResource(Rez.Strings.PointsPerSets) as String, cfg.pointsToWin.toString()],
            [WatchUi.loadResource(Rez.Strings.LastSetPoints) as String, cfg.lastSetPoints.toString()],
            [WatchUi.loadResource(Rez.Strings.PointsDifferenceOf2) as String, cfg.mustWinByTwo ? WatchUi.loadResource(Rez.Strings.YesString) as String : WatchUi.loadResource(Rez.Strings.NoString)],
            [WatchUi.loadResource(Rez.Strings.SideChangeAtPoints) as String, cfg.changeSideEvery.toString() + WatchUi.loadResource(Rez.Strings.PointsString) as String],
            [WatchUi.loadResource(Rez.Strings.TiebreakSideChangeAtPoints) as String, cfg.changeSideEveryTiebreak.toString() + WatchUi.loadResource(Rez.Strings.PointsString) as String],
            [WatchUi.loadResource(Rez.Strings.ChangeSidePerSet) as String,  cfg.changeSideEachSet ? WatchUi.loadResource(Rez.Strings.YesString) as String : WatchUi.loadResource(Rez.Strings.NoString)],
            [WatchUi.loadResource(Rez.Strings.GpsTracking) as String, cfg.gpsEnabled ? WatchUi.loadResource(Rez.Strings.OnString) as String : WatchUi.loadResource(Rez.Strings.OffString) as String],
            [WatchUi.loadResource(Rez.Strings.VibrationSetting) as String,  cfg.vibrationEnabled ? WatchUi.loadResource(Rez.Strings.OnString) as String : WatchUi.loadResource(Rez.Strings.OffString) as String],
            [WatchUi.loadResource(Rez.Strings.Quit) as String, ""]
        ] as Array;
    }

    private function _drawScrollDots(dc as Graphics.Dc, cx as Number, y as Number) as Void {
        var dotSpacing = 8;
        var total = SETTING_COUNT;
        var startX = cx - (total * dotSpacing) / 2;
        for (var i = 0; i < total; i++) {
            if (i == _selectedItem) {
                dc.setColor(AppColors.COLOR_AMBER, AppColors.COLOR_BG);
                dc.fillCircle(startX + i * dotSpacing, y, 3);
            } else {
                dc.setColor(AppColors.COLOR_DOT_IDLE, AppColors.COLOR_BG);
                dc.fillCircle(startX + i * dotSpacing, y, 2);
            }
        }
    }

    function getSelectedItem() as Number { return _selectedItem; }
    function setSelectedItem(i as Number) as Void {
        _selectedItem = i;
        if (_selectedItem < 0) { _selectedItem = SETTING_COUNT - 1; }
        if (_selectedItem >= SETTING_COUNT) { _selectedItem = 0; }
    }

    function getCurrentPreset() as Number {
        return _currentPreset;
    }

    function setPreset(preset as Number) as Void {
        _currentPreset = preset;
    }

    private function _colorName(color as Number) as String {
        switch (color) {
            case AppColors.TEAM_COLOR_RED:    return WatchUi.loadResource(Rez.Strings.RedColor) as String;
            case AppColors.TEAM_COLOR_BLUE:   return WatchUi.loadResource(Rez.Strings.BlueColor) as String;
            case AppColors.TEAM_COLOR_YELLOW: return WatchUi.loadResource(Rez.Strings.YellowColor) as String;
            case AppColors.TEAM_COLOR_WHITE:  return WatchUi.loadResource(Rez.Strings.WhiteColor) as String;            
            case AppColors.TEAM_COLOR_GREEN:  return WatchUi.loadResource(Rez.Strings.GreenColor) as String;
            case AppColors.TEAM_COLOR_PINK:   return WatchUi.loadResource(Rez.Strings.PinkColor) as String;
            case AppColors.TEAM_COLOR_PURPLE: return WatchUi.loadResource(Rez.Strings.PurpleColor) as String;
            default:                          return WatchUi.loadResource(Rez.Strings.DefaultColor) as String;
        }
    }
}

// ── Delegate ───────────────────────────────────────────────────────────────
class SettingsDelegate extends WatchUi.BehaviorDelegate {

    private var _view as SettingsView;
    private var _ctrl as MatchController;

    function initialize(view as SettingsView, ctrl as MatchController) {
        BehaviorDelegate.initialize();
        _view = view;
        _ctrl = ctrl;
    }

    // UP → move selection up
    function onPreviousPage() as Boolean {
        _view.setSelectedItem(_view.getSelectedItem() - 1);
        WatchUi.requestUpdate();
        return true;
    }

    // DOWN → move selection down
    function onNextPage() as Boolean {
        _view.setSelectedItem(_view.getSelectedItem() + 1);
        WatchUi.requestUpdate();
        return true;
    }

    // START/STOP → change value OR start match OR quit
    function onSelect() as Boolean {
        var item = _view.getSelectedItem();
        var cfg  = _ctrl.config;

        switch (item) {
            case SETTING_PRESET:
                var next = (_view.getCurrentPreset() + 1) % MatchPresets.presetCount();
                _view.setPreset(next);
                MatchPresets.applyPreset(next, _ctrl.config);
                break;
            case SETTING_START:
                _startMatch();
                return true;
            case SETTING_MAX_SETS:
                cfg.maxSets = _cycle(cfg.maxSets, [1, 3, 5]);
                break;
            case SETTING_POINTS_TO_WIN:
                cfg.pointsToWin = _cycleNum(cfg.pointsToWin, 9, 25, 1);
                break;
            case SETTING_LAST_SET_POINTS:
                cfg.lastSetPoints = _cycleNum(cfg.lastSetPoints, 11, 21, 1);
                break;
            case SETTING_WIN_BY_TWO:
                cfg.mustWinByTwo = !cfg.mustWinByTwo;
                break;
            case SETTING_CHANGE_SIDE_EVR:
                cfg.changeSideEvery = _cycleNum(cfg.changeSideEvery, 0, 15, 1);
                break;
            case SETTING_CHANGE_SIDE_TIE:
                cfg.changeSideEveryTiebreak = _cycleNum(cfg.changeSideEveryTiebreak, 0, 15, 1);
                break;
            case SETTING_CHANGE_SIDE_SET:
                cfg.changeSideEachSet = !cfg.changeSideEachSet;
                break;
            case SETTING_FIRST_SERVE:
                cfg.firstServeTeam = (cfg.firstServeTeam == 1) ? 2 : 1;
                _ctrl.serveTeam = cfg.firstServeTeam;
                break;
            case SETTING_FIRST_SERVER_A:
                cfg.firstServerA = (cfg.firstServerA == 1) ? 2 : 1;
                break;
            case SETTING_FIRST_SERVER_B:
                cfg.firstServerB = (cfg.firstServerB == 1) ? 2 : 1;
                break;
            case SETTING_GPS:
                cfg.gpsEnabled = !cfg.gpsEnabled;
                break;
            case SETTING_VIBRATION:
                cfg.vibrationEnabled = !cfg.vibrationEnabled;
                break;
            case SETTING_COLOR_A:
                cfg.teamColorA = _cycleColor(cfg.teamColorA);
                break;
            case SETTING_COLOR_B:
                cfg.teamColorB = _cycleColor(cfg.teamColorB);
                break;
            case SETTING_QUIT:
                System.exit();
                return true;
        }
        WatchUi.requestUpdate();
        return true;
    }

    // BACK → same as quit
    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }

    private function _startMatch() as Void {
        _ctrl.startMatch();
        var matchView     = new MatchView(_ctrl);
        var matchDelegate = new MatchDelegate(matchView, _ctrl);
        WatchUi.pushView(matchView, matchDelegate, WatchUi.SLIDE_UP);
    }

    private function _cycle(current as Number, options as Array<Number>) as Number {
        for (var i = 0; i < options.size(); i++) {
            if (options[i] == current) {
                return options[(i + 1) % options.size()];
            }
        }
        return options[0];
    }

    private function _cycleNum(current as Number, min as Number, max as Number, step as Number) as Number {
        var next = current + step;
        if (next > max) { return min; }
        return next;
    }

    private function _cycleColor(current as Number) as Number {
        var colors = [
            AppColors.TEAM_COLOR_NONE,
            AppColors.TEAM_COLOR_RED,
            AppColors.TEAM_COLOR_BLUE,
            AppColors.TEAM_COLOR_YELLOW,
            AppColors.TEAM_COLOR_WHITE,            
            AppColors.TEAM_COLOR_GREEN,
            AppColors.TEAM_COLOR_PINK,
            AppColors.TEAM_COLOR_PURPLE
        ];
        for (var i = 0; i < colors.size(); i++) {
            if (colors[i] == current) {
                return colors[(i + 1) % colors.size()];
            }
        }
        return AppColors.TEAM_COLOR_NONE;
    }
}
