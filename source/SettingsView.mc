// SettingsView.mc
// Pre-match configuration screen
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

// ── Settings menu items ────────────────────────────────────────────────────
enum SettingItem {
    SETTING_MAX_SETS           = 0,
    SETTING_POINTS_TO_WIN      = 1,
    SETTING_LAST_SET_POINTS    = 2,
    SETTING_WIN_BY_TWO         = 3,
    SETTING_CHANGE_SIDE_EVR    = 4,
    SETTING_CHANGE_SIDE_TIE    = 5,
    SETTING_CHANGE_SIDE_SET    = 6,
    SETTING_FIRST_SERVE        = 7,
    SETTING_FIRST_SERVER_A     = 8,
    SETTING_FIRST_SERVER_B     = 9,
    SETTING_START_MATCH        = 10,
    SETTING_COUNT              = 11
}

class SettingsView extends WatchUi.View {

    private var _ctrl as MatchController;
    private var _selectedItem as Number = 0;

    function initialize(ctrl as MatchController) {
        View.initialize();
        _ctrl = ctrl;
    }

    function onLayout(dc as Graphics.Dc) as Void { }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;

        // Title
        dc.setColor(0xFFAA00, Graphics.COLOR_BLACK); // amber
        dc.drawText(cx, 10, Graphics.FONT_SMALL, "BEACH VOLLEYBALL", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx, 28, Graphics.FONT_TINY,  "MATCH SETTINGS",   Graphics.TEXT_JUSTIFY_CENTER);

        // Horizontal divider
        dc.setColor(0xFFAA00, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(20, 46, w - 20, 46);

        var cfg = _ctrl.config;
        var items = _buildItems(cfg);
        var startY = 52;
        var lineH  = 24;

        for (var i = 0; i < items.size(); i++) {
            var y = startY + i * lineH;
            if (i == _selectedItem) {
                dc.setColor(Graphics.COLOR_BLACK, 0xFFAA00);
                dc.fillRectangle(0, y - 2, w, lineH);
                dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
            } else if (i == SETTING_START_MATCH) {
                dc.setColor(0x00FF00, Graphics.COLOR_TRANSPARENT);
            } else {
                dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            }
            dc.drawText(10, y, Graphics.FONT_TINY, items[i], Graphics.TEXT_JUSTIFY_LEFT);
        }
    }

    private function _buildItems(cfg as MatchConfig) as Array<String> {
        return [
            "First Serve:   " + (cfg.firstServeTeam == 1 ? "Team A" : "Team B"),  // see note below
            "A starts:      P" + cfg.firstServerA,
            "B starts:      P" + cfg.firstServerB,
            "Sets:          " + cfg.maxSets,
            "Pts/Set:       " + cfg.pointsToWin,
            "Last Set Pts:  " + cfg.lastSetPoints,
            "Win by 2:      " + (cfg.mustWinByTwo ? "Yes" : "No"),
            "Side chg/pts:  " + cfg.changeSideEvery,
            "Side chg/tie:  " + cfg.changeSideEveryTiebreak,
            "Side chg/set:  " + (cfg.changeSideEachSet ? "Yes" : "No"),            
            "▶  START MATCH"
        ] as Array<String>;
    }

    function getSelectedItem() as Number { return _selectedItem; }
    function setSelectedItem(i as Number) as Void {
        _selectedItem = i;
        if (_selectedItem < 0) { _selectedItem = SETTING_COUNT - 1; }
        if (_selectedItem >= SETTING_COUNT) { _selectedItem = 0; }
    }
}

class SettingsDelegate extends WatchUi.BehaviorDelegate {

    private var _view as SettingsView;
    private var _ctrl as MatchController;

    function initialize(view as SettingsView, ctrl as MatchController) {
        BehaviorDelegate.initialize();
        _view = view;
        _ctrl = ctrl;
    }

    // UP button – move selection up
    function onPreviousPage() as Boolean {
        _view.setSelectedItem(_view.getSelectedItem() - 1);
        WatchUi.requestUpdate();
        return true;
    }

    // DOWN button – move selection down
    function onNextPage() as Boolean {
        _view.setSelectedItem(_view.getSelectedItem() + 1);
        WatchUi.requestUpdate();
        return true;
    }

    // SELECT button – change value or start
    function onSelect() as Boolean {
        var item = _view.getSelectedItem();
        var cfg  = _ctrl.config;

        switch (item) {
            case SETTING_MAX_SETS:
                cfg.maxSets = _cycle(cfg.maxSets, [1, 3, 5]);
                break;
            case SETTING_POINTS_TO_WIN:
                cfg.pointsToWin = _cycleNum(cfg.pointsToWin, 15, 25, 1);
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
                if (cfg has :firstServeTeam) {
                    cfg.firstServeTeam = (cfg.firstServeTeam == 1) ? 2 : 1;
                    _ctrl.serveTeam = cfg.firstServeTeam;
                }
                break;
            case SETTING_FIRST_SERVER_A:
                cfg.firstServerA = (cfg.firstServerA == 1) ? 2 : 1;
                break;
            case SETTING_FIRST_SERVER_B:
                cfg.firstServerB = (cfg.firstServerB == 1) ? 2 : 1;
                break;
            case SETTING_START_MATCH:
                _startMatch();
                return true;
        }
        WatchUi.requestUpdate();
        return true;
    }

    // BACK button – exit app from settings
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

    // Cycle through a fixed array of values
    private function _cycle(current as Number, options as Array<Number>) as Number {
        for (var i = 0; i < options.size(); i++) {
            if (options[i] == current) {
                return options[(i + 1) % options.size()];
            }
        }
        return options[0];
    }

    // Cycle a number between min and max (wraps)
    private function _cycleNum(current as Number, min as Number, max as Number, step as Number) as Number {
        var next = current + step;
        if (next > max) { return min; }
        return next;
    }
}
