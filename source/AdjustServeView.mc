// AdjustServeView.mc
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

enum ServeItem {
    SERVE_TEAM     = 0,
    SERVE_PLAYER_A = 1,
    SERVE_PLAYER_B = 2,
    SERVE_CONFIRM  = 3,
    SERVE_COUNT    = 4
}

class AdjustServeView extends WatchUi.View {

    private var _ctrl as MatchController;
    private var _selectedItem as Number = 0;
    private var _team    as Number = 0;
    private var _playerA as Number = 0;
    private var _playerB as Number = 0;
        
    private const COLOR_AMBER  = 0xFFAA00;
    private const COLOR_WHITE  = 0xFFFFFF;
    private const COLOR_GRAY   = 0x888888;
    private const COLOR_GREEN  = 0x00CC44;
    private const COLOR_RED    = 0xFF3333;
    private const COLOR_BG     = 0x000000;
    private const LINE_W       = 4;

    function initialize(ctrl as MatchController) {
        View.initialize();
        _ctrl    = ctrl;
        _team = ctrl.serveTeam;
        // Snapshot current state when screen opens
        if (ctrl.serveTeam == 1) {
            // Team A serving — show actual values
            _playerA = ctrl.currentServerA;
            // Team B not serving — show opposite (what they'll actually serve next)
            _playerB = (ctrl.currentServerB == 1) ? 2 : 1;
        } else {
            // Team B serving — show actual values
            _playerB = ctrl.currentServerB;
            // Team A not serving — show opposite (what they'll actually serve next)
            _playerA = (ctrl.currentServerA == 1) ? 2 : 1;
        }  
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

        // ── Active item ────────────────────────────────────────────
        if (_selectedItem == SERVE_CONFIRM) {
            // Confirm button style
            dc.setColor(COLOR_GREEN, COLOR_BG);
            dc.fillRectangle(lineX, labelY, LINE_W, 52);
            dc.drawText(textX, labelY + 4, Graphics.FONT_MEDIUM,                
                WatchUi.loadResource(Rez.Strings.ConfirmString) as String, Graphics.TEXT_JUSTIFY_LEFT);
        } else {
            dc.setColor(COLOR_AMBER, COLOR_BG);
            dc.fillRectangle(lineX, labelY, LINE_W, 52);
            dc.setColor(COLOR_WHITE, COLOR_BG);
            dc.drawText(textX, labelY, Graphics.FONT_SMALL,
                labels[_selectedItem], Graphics.TEXT_JUSTIFY_LEFT);
            dc.setColor(COLOR_AMBER, COLOR_BG);
            dc.drawText(textX, valueY, Graphics.FONT_LARGE,
                values[_selectedItem], Graphics.TEXT_JUSTIFY_LEFT);
        }

        // ── Peek of next item ──────────────────────────────────────
        var nextIdx = (_selectedItem + 1) % SERVE_COUNT;
        dc.setColor(0x333333, COLOR_BG);
        dc.drawLine(textX, 168, w - 20, 168);
        dc.setColor(COLOR_GRAY, COLOR_BG);
        if (nextIdx == SERVE_CONFIRM) {
            dc.drawText(textX, 172, Graphics.FONT_TINY,
                WatchUi.loadResource(Rez.Strings.ConfirmString) as String, Graphics.TEXT_JUSTIFY_LEFT);
        } else {
            dc.drawText(textX, 172, Graphics.FONT_XTINY,
                labels[nextIdx], Graphics.TEXT_JUSTIFY_LEFT);
            dc.setColor(0x555555, COLOR_BG);
            dc.drawText(textX, 190, Graphics.FONT_XTINY,
                values[nextIdx], Graphics.TEXT_JUSTIFY_LEFT);
        }
        // ── Scroll dots ────────────────────────────────────────────
        _drawScrollDots(dc, cx, h - 8);
    }

    private function _buildLabels() as Array<String> {
        return [
            WatchUi.loadResource(Rez.Strings.ServerTeam) as String,
            WatchUi.loadResource(Rez.Strings.TeamA) as String +" " + WatchUi.loadResource(Rez.Strings.ServerString) as String,
            WatchUi.loadResource(Rez.Strings.TeamB) as String +" " + WatchUi.loadResource(Rez.Strings.ServerString) as String,
            WatchUi.loadResource(Rez.Strings.ConfirmString) as String
        ] as Array<String>;
    }

    private function _buildValues() as Array<String> {        
        return [
            _team == 1 ? WatchUi.loadResource(Rez.Strings.TeamA) as String : WatchUi.loadResource(Rez.Strings.TeamB) as String,
            WatchUi.loadResource(Rez.Strings.PlayerString) as String + _playerA.toString(),
            WatchUi.loadResource(Rez.Strings.PlayerString) as String + _playerB.toString()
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

    function getTeam()    as Number { return _team; }
    function getPlayerA() as Number { return _playerA; }
    function getPlayerB() as Number { return _playerB; }

    function toggleCurrentValue() as Void {
        switch (_selectedItem) {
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
    }
}

class AdjustServeDelegate extends WatchUi.BehaviorDelegate {

    private var _view as AdjustServeView;
    private var _ctrl as MatchController;   

    function initialize(view as AdjustServeView, ctrl as MatchController) {
        BehaviorDelegate.initialize();
        _view = view;
        _ctrl = ctrl;    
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
        if (_view.getSelectedItem() == SERVE_CONFIRM) {
            // Apply changes
            _ctrl.adjustServe(
                _view.getTeam(),
                _view.getPlayerA(),
                _view.getPlayerB()
            );
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        } else {
            // Toggle the current item value
            _view.toggleCurrentValue();
            WatchUi.requestUpdate();
        }
        return true;
    }

    // BACK → apply all changes at once and return
    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}