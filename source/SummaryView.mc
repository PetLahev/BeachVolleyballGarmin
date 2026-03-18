// SummaryView.mc
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

class SummaryView extends WatchUi.View {

    private var _ctrl as MatchController;
    private var _page as Number = 0;

    private const COLOR_BG     = 0x000000;
    private const COLOR_AMBER  = 0xFFBB00;
    private const COLOR_WHITE  = 0xFFFFFF;
    private const COLOR_GRAY   = 0xAAAAAA;
    private const COLOR_GREEN  = 0x00FF00;
    private const COLOR_RED    = 0xFF0000;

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

        if (_page == 0) {
            _drawPage1(dc, w, h, cx);
        } else {
            _drawPage2(dc, w, h, cx);
        }

        // Page indicator dots
        dc.setColor(_page == 0 ? COLOR_AMBER : COLOR_GRAY, COLOR_BG);
        dc.fillCircle(cx - 8, h - 10, 4);
        dc.setColor(_page == 1 ? COLOR_AMBER : COLOR_GRAY, COLOR_BG);
        dc.fillCircle(cx + 8, h - 10, 4);
    }

    // ── Page 1: Result + Sets + Time ──────────────────────────────
    private function _drawPage1(dc as Graphics.Dc, w as Number,
                                 h as Number, cx as Number) as Void {
        // ── TOP: Match result (big sets score) ─────────────────────
        var resultY = 10;
        dc.setColor(COLOR_GREEN, COLOR_BG);
        dc.drawText(cx - 20, resultY, Graphics.FONT_NUMBER_HOT,
            _ctrl.setsWonA.toString(), Graphics.TEXT_JUSTIFY_RIGHT);
        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawText(cx, resultY + 25, Graphics.FONT_LARGE,
            ":", Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(COLOR_RED, COLOR_BG);
        dc.drawText(cx + 20, resultY, Graphics.FONT_NUMBER_HOT,
            _ctrl.setsWonB.toString(), Graphics.TEXT_JUSTIFY_LEFT);

        // ── MIDDLE: Set scores ──────────────────────────────────────
        // Calculate vertical space available between score and time
        // Score bottom ≈ y+80, time at bottom ≈ h-30, available ≈ 130px
        // Each row = 130 / maxSets
        var setsCount = _ctrl.setHistory.size();
        var availableH = (h - 110) - 100; // between score bottom and time
        var rowH = setsCount > 0 ? availableH / setsCount : 20;
        if (rowH > 24) { rowH = 24; }
        if (rowH < 16) { rowH = 16; }

        var setsStartY = 90;
        for (var i = 0; i < setsCount; i++) {
            var s = _ctrl.setHistory[i] as SetStats;
            var dur = MatchController.formatMs(s.durationMs);
            dc.setColor(s.winner == 1 ? COLOR_GREEN : COLOR_RED, COLOR_BG);
            dc.drawText(cx, setsStartY + i * rowH, Graphics.FONT_XTINY,
                "Set " + (i+1) + ": " + s.pointsTeamA + "-" + s.pointsTeamB +
                " (" + dur + ")",
                Graphics.TEXT_JUSTIFY_CENTER);
        }

        // ── BOTTOM: Total match time ────────────────────────────────
        dc.setColor(0x333333, COLOR_BG);
        dc.drawLine(20, h - 60, w - 20, h - 60);
        dc.setColor(COLOR_AMBER, COLOR_BG);
        dc.drawText(cx, h - 54, Graphics.FONT_TINY,
            WatchUi.loadResource(Rez.Strings.MatchTimeLabel) as String +
            ": " + MatchController.formatMs(_ctrl.elapsedMatchMs()),
            Graphics.TEXT_JUSTIFY_CENTER);
    }

    // ── Page 2: Winner + Sensors ───────────────────────────────────
    private function _drawPage2(dc as Graphics.Dc, w as Number,
                                 h as Number, cx as Number) as Void {
        var y = 16;

        // Winner on two lines
        var winColor = (_ctrl.matchWinner == 1) ? COLOR_GREEN : COLOR_RED;
        var teamStr = (_ctrl.matchWinner == 1)
            ? WatchUi.loadResource(Rez.Strings.TeamA) as String
            : WatchUi.loadResource(Rez.Strings.TeamB) as String;
        var wonStr = WatchUi.loadResource(Rez.Strings.WonString) as String;

        dc.setColor(winColor, COLOR_BG);
        dc.drawText(cx, y, Graphics.FONT_MEDIUM, teamStr, Graphics.TEXT_JUSTIFY_CENTER);
        y += 30;
        dc.drawText(cx, y, Graphics.FONT_MEDIUM, wonStr, Graphics.TEXT_JUSTIFY_CENTER);
        y += 36;

        dc.setColor(0x333333, COLOR_BG);
        dc.drawLine(20, y, w - 20, y);
        y += 12;

        // Sensor rows
        var heartImg = WatchUi.loadResource(Rez.Drawables.HeartIcon) as WatchUi.BitmapResource;
        var calImg   = WatchUi.loadResource(Rez.Drawables.CaloriesIcon) as WatchUi.BitmapResource;
        var distImg  = WatchUi.loadResource(Rez.Drawables.DistanceIcon) as WatchUi.BitmapResource;

        var calStr  = _ctrl.calories.toString() + " kcal";
        var distStr = (_ctrl.distanceM >= 1000.0f)
            ? ((_ctrl.distanceM / 1000.0f).format("%.1f")) + " km"
            : _ctrl.distanceM.format("%.0f") + " m";
        var hrStr   = (_ctrl.heartRate > 0)
            ? _ctrl.heartRate.toString() + " bpm" : "-- bpm";

        _drawStatRow(dc, cx, y, calImg,   calStr,  w);  y += 28;
        _drawStatRow(dc, cx, y, distImg,  distStr, w);  y += 28;
        _drawStatRow(dc, cx, y, heartImg, hrStr,   w);  y += 32;

        dc.setColor(0x333333, COLOR_BG);
        dc.drawLine(20, y, w - 20, y);
        y += 10;

        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawText(cx, y, Graphics.FONT_XTINY,
            WatchUi.loadResource(Rez.Strings.SavedToGarmin) as String,
            Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function _drawStatRow(dc as Graphics.Dc, cx as Number, y as Number,
                                   icon as WatchUi.BitmapResource?,
                                   value as String, w as Number) as Void {
        if (icon != null) {
            dc.drawBitmap(40, y, icon);
        }
        dc.setColor(COLOR_WHITE, COLOR_BG);
        dc.drawText(w - 40, y, Graphics.FONT_TINY, value, Graphics.TEXT_JUSTIFY_RIGHT);
    }

    function nextPage() as Void {
        _page = (_page + 1) % 2;
        WatchUi.requestUpdate();
    }

    function prevPage() as Void {
        _page = (_page - 1 + 2) % 2;
        WatchUi.requestUpdate();
    }

    function resetPage() as Void {
        _page = 0;
    }
}

// ── Delegate ───────────────────────────────────────────────────────
class SummaryDelegate extends WatchUi.BehaviorDelegate {

    private var _view as SummaryView;
    private var _ctrl as MatchController;

    function initialize(view as SummaryView, ctrl as MatchController) {
        BehaviorDelegate.initialize();
        _view = view;
        _ctrl = ctrl;
    }

    function onPreviousPage() as Boolean {
        _view.prevPage();
        return true;
    }

    function onNextPage() as Boolean {
        _view.nextPage();
        return true;
    }

    function onSelect() as Boolean {
        _goToSettings();
        return true;
    }

    function onBack() as Boolean {
        _goToSettings();
        return true;
    }

    private function _goToSettings() as Void {
        var settingsView     = new SettingsView(_ctrl);
        var settingsDelegate = new SettingsDelegate(settingsView, _ctrl);
        WatchUi.switchToView(settingsView, settingsDelegate, WatchUi.SLIDE_DOWN);
    }
}