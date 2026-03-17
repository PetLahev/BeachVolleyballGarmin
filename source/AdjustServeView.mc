// AdjustServeView.mc
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

enum ServeItem {
    SERVE_TEAM    = 0,
    SERVE_PLAYER_A = 1,
    SERVE_PLAYER_B = 2,
    SERVE_COUNT    = 3
}

class AdjustServeView extends WatchUi.View {

    private var _ctrl as MatchController;
    private var _selectedItem as Number = 0;
    private var _team    as Number = 0;
    private var _playerA as Number = 0;
    private var _playerB as Number = 0;
    private var _hasLocalValues as Boolean = false;

    private const COLOR_AMBER  = 0xFFAA00;
    private const COLOR_WHITE  = 0xFFFFFF;
    private const COLOR_GRAY   = 0x888888;
    private const COLOR_GREEN  = 0x00CC44;
    private const COLOR_RED    = 0xFF3333;
    private const COLOR_BG     = 0x000000;
    private const LINE_W       = 4;

    function initialize(ctrl as MatchController) {
        View.initialize();
        _ctrl = ctrl;
    }

    function onLayout(dc as Graphics.Dc) as Void { }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(COLOR_BG, COLOR_BG);
        dc.clear();

        var w  = dc.getWidth();
        var h  = dc.getHeight();
        var cx = w / 2;

        // ── Title ──────────────────────────────────────────────────
        dc.setColor(COLOR_AMBER, COLOR_BG);
        dc.drawText(cx, 20, Graphics.FONT_XTINY, WatchUi.loadResource(Rez.Strings.AdjustServeString) as String, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawLine(20, 42, w - 20, 42);

        // ── Current item ───────────────────────────────────────────
        var lineX = 20;
        var textX = 32;
        var labelY = 90;
        var valueY = 118;

        var labels = _buildLabels();
        var values = _buildValues();

        // Amber vertical line
        dc.setColor(COLOR_AMBER, COLOR_BG);
        dc.fillRectangle(lineX, labelY, LINE_W, 52);

        // Label
        dc.setColor(COLOR_WHITE, COLOR_BG);
        dc.drawText(textX, labelY, Graphics.FONT_XTINY,
            labels[_selectedItem], Graphics.TEXT_JUSTIFY_LEFT);

        // Value (big, amber)
        dc.setColor(COLOR_AMBER, COLOR_BG);
        dc.drawText(textX, valueY, Graphics.FONT_SMALL,
            values[_selectedItem], Graphics.TEXT_JUSTIFY_LEFT);

        // ── Peek of next item ──────────────────────────────────────
        var nextIdx = (_selectedItem + 1) % SERVE_COUNT;
        dc.setColor(0x333333, COLOR_BG);
        dc.drawLine(textX, 168, w - 20, 168);
        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawText(textX, 172, Graphics.FONT_XTINY,
            labels[nextIdx], Graphics.TEXT_JUSTIFY_LEFT);
        dc.setColor(0x555555, COLOR_BG);
        dc.drawText(textX, 190, Graphics.FONT_XTINY,
            values[nextIdx], Graphics.TEXT_JUSTIFY_LEFT);

        // ── Scroll dots ────────────────────────────────────────────
        _drawScrollDots(dc, cx, h - 8);
    }

    private function _buildLabels() as Array<String> {
        return [
            WatchUi.loadResource(Rez.Strings.ServerTeam) as String,
            WatchUi.loadResource(Rez.Strings.TeamA) as String +" " + WatchUi.loadResource(Rez.Strings.ServerString) as String,
            WatchUi.loadResource(Rez.Strings.TeamB) as String +" " + WatchUi.loadResource(Rez.Strings.ServerString) as String
        ] as Array<String>;
    }

    private function _buildValues() as Array<String> {
        var team    = _hasLocalValues ? _team    : _ctrl.serveTeam;
        var playerA = _hasLocalValues ? _playerA : _ctrl.currentServerA;
        var playerB = _hasLocalValues ? _playerB : _ctrl.currentServerB;
        return [
            team == 1 ? WatchUi.loadResource(Rez.Strings.TeamA) as String : WatchUi.loadResource(Rez.Strings.TeamB) as String,
            WatchUi.loadResource(Rez.Strings.PlayerString) as String + playerA.toString(),
            WatchUi.loadResource(Rez.Strings.PlayerString) as String + playerB.toString()
        ] as Array<String>;
    }

    private function _drawScrollDots(dc as Graphics.Dc, cx as Number, y as Number) as Void {
        var dotSpacing = 12;
        var startX = cx - (SERVE_COUNT * dotSpacing) / 2;
        for (var i = 0; i < SERVE_COUNT; i++) {
            if (i == _selectedItem) {
                dc.setColor(COLOR_AMBER, COLOR_BG);
                dc.fillCircle(startX + i * dotSpacing, y, 3);
            } else {
                dc.setColor(0x444444, COLOR_BG);
                dc.fillCircle(startX + i * dotSpacing, y, 2);
            }
        }
    }

    function getSelectedItem() as Number { return _selectedItem; }
    function setSelectedItem(i as Number) as Void {
        _selectedItem = i;
        if (_selectedItem < 0) { _selectedItem = SERVE_COUNT - 1; }
        if (_selectedItem >= SERVE_COUNT) { _selectedItem = 0; }
    }

    function setValues(team as Number, playerA as Number, playerB as Number) as Void {
        _team    = team;
        _playerA = playerA;
        _playerB = playerB;
        _hasLocalValues = true;
    }
}

class AdjustServeDelegate extends WatchUi.BehaviorDelegate {

    private var _view as AdjustServeView;
    private var _ctrl as MatchController;
    private var _team as Number;
    private var _playerA as Number;
    private var _playerB as Number;

    function initialize(view as AdjustServeView, ctrl as MatchController) {
        BehaviorDelegate.initialize();
        _view = view;
        _ctrl = ctrl;
        // Take a snapshot of current values when screen opens
        _team    = ctrl.serveTeam;
        _playerA = ctrl.currentServerA;
        _playerB = ctrl.currentServerB;
    }

    // UP → previous item
    function onPreviousPage() as Boolean {
        _view.setSelectedItem(_view.getSelectedItem() - 1);
        WatchUi.requestUpdate();
        return true;
    }

    // DOWN → next item
    function onNextPage() as Boolean {
        _view.setSelectedItem(_view.getSelectedItem() + 1);
        WatchUi.requestUpdate();
        return true;
    }

    // START/STOP → change value immediately
    function onSelect() as Boolean {
        var item = _view.getSelectedItem();
        switch (item) {
            case SERVE_TEAM:
                _team = (_team == 1) ? 2 : 1;
                break;
            case SERVE_PLAYER_A:
                _playerA = (_playerA == 1) ? 2 : 1;
                break;
            case SERVE_PLAYER_B:
                _playerB = (_playerB == 1) ? 2 : 1;
                break;
        }
        // Update view to reflect local changes
        _view.setValues(_team, _playerA, _playerB);
        WatchUi.requestUpdate();
        return true;        
    }

    // BACK → apply all changes at once and return
    function onBack() as Boolean {
        _ctrl.adjustServe(_team, _playerA, _playerB);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}