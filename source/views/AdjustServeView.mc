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

    private var _selectedItem as Number = 0;
    private var _team    as Number = 0;
    private var _playerA as Number = 0;
    private var _playerB as Number = 0;

    // Loaded once: during a match this view is redrawn every second
    private var _labels     as Array<String>;
    private var _strTitle   as String;
    private var _strConfirm as String;
    private var _strTeamA   as String;
    private var _strTeamB   as String;
    private var _strPlayer  as String;

    private const LINE_W = 4;

    function initialize(ctrl as MatchController) {
        View.initialize();
        _strTitle   = WatchUi.loadResource(Rez.Strings.AdjustServeString) as String;
        _strConfirm = WatchUi.loadResource(Rez.Strings.ConfirmString) as String;
        _strTeamA   = WatchUi.loadResource(Rez.Strings.TeamA) as String;
        _strTeamB   = WatchUi.loadResource(Rez.Strings.TeamB) as String;
        _strPlayer  = WatchUi.loadResource(Rez.Strings.PlayerString) as String;
        var server  = WatchUi.loadResource(Rez.Strings.ServerString) as String;
        _labels = [
            WatchUi.loadResource(Rez.Strings.ServerTeam) as String,
            _strTeamA + " " + server,
            _strTeamB + " " + server,
            _strConfirm
        ];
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
        dc.setColor(AppColors.COLOR_BG, AppColors.COLOR_BG);
        dc.clear();

        var w  = dc.getWidth();
        var h  = dc.getHeight();
        var cx = w / 2;

        // ── Title ──────────────────────────────────────────────────
        dc.setColor(AppColors.COLOR_AMBER, AppColors.COLOR_BG);
        dc.drawText(cx, AppLayout.ADJUST_TITLE_Y, Graphics.FONT_XTINY, _strTitle, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawLine(20, AppLayout.ADJUST_LINE_Y, w - 20, AppLayout.ADJUST_LINE_Y);

        // ── Current item ───────────────────────────────────────────
        var lineX = 20;
        var textX = 32;
        var labelY = AppLayout.ADJUST_LABEL_Y;
        var valueY = AppLayout.ADJUST_VALUE_Y;

        var labels = _labels;
        var values = _buildValues();

        // Amber vertical line
        dc.setColor(AppColors.COLOR_AMBER, AppColors.COLOR_BG);
        dc.fillRectangle(lineX, labelY, LINE_W, AppLayout.ADJUST_INDICATOR_H);

        // ── Active item ────────────────────────────────────────────
        if (_selectedItem == SERVE_CONFIRM) {
            // Confirm button style
            dc.setColor(AppColors.COLOR_GREEN, AppColors.COLOR_BG);
            dc.fillRectangle(lineX, labelY, LINE_W, AppLayout.ADJUST_INDICATOR_H);
            dc.drawText(textX, labelY + 4, Graphics.FONT_MEDIUM,
                _strConfirm, Graphics.TEXT_JUSTIFY_LEFT);
        } else {
            dc.setColor(AppColors.COLOR_AMBER, AppColors.COLOR_BG);
            dc.fillRectangle(lineX, labelY, LINE_W, 52);
            dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
            dc.drawText(textX, labelY, Graphics.FONT_SMALL,
                labels[_selectedItem], Graphics.TEXT_JUSTIFY_LEFT);
            dc.setColor(AppColors.COLOR_AMBER, AppColors.COLOR_BG);
            dc.drawText(textX, valueY, Graphics.FONT_LARGE,
                values[_selectedItem], Graphics.TEXT_JUSTIFY_LEFT);
        }

        // ── Peek of next item ──────────────────────────────────────
        var nextIdx = (_selectedItem + 1) % SERVE_COUNT;
        dc.setColor(AppColors.COLOR_DIVIDER, AppColors.COLOR_BG);
        dc.drawLine(textX, AppLayout.MENU_PEEK_LINE_Y, w - 20, AppLayout.MENU_PEEK_LINE_Y);
        dc.setColor(AppColors.COLOR_GRAY, AppColors.COLOR_BG);
        if (nextIdx == SERVE_CONFIRM) {
            dc.drawText(textX, AppLayout.MENU_PEEK_LABEL_Y, Graphics.FONT_TINY,
                _strConfirm, Graphics.TEXT_JUSTIFY_LEFT);
        } else {
            dc.drawText(textX, AppLayout.MENU_PEEK_LABEL_Y, Graphics.FONT_XTINY,
                labels[nextIdx], Graphics.TEXT_JUSTIFY_LEFT);
            dc.setColor(AppColors.COLOR_GRAY_DIM, AppColors.COLOR_BG);
            dc.drawText(textX, AppLayout.MENU_PEEK_VALUE_Y, Graphics.FONT_XTINY,
                values[nextIdx], Graphics.TEXT_JUSTIFY_LEFT);
        }
        // ── Scroll dots ────────────────────────────────────────────
        _drawScrollDots(dc, cx, h - 8);
    }

    private function _buildValues() as Array<String> {
        return [
            _team == 1 ? _strTeamA : _strTeamB,
            _strPlayer + _playerA.toString(),
            _strPlayer + _playerB.toString()
        ];
    }

    private function _drawScrollDots(dc as Graphics.Dc, cx as Number, y as Number) as Void {
        var dotSpacing = 12;
        var startX = cx - (SERVE_COUNT * dotSpacing) / 2;
        for (var i = 0; i < SERVE_COUNT; i++) {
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
