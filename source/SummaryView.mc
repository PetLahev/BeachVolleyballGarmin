// SummaryView.mc
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

class SummaryView extends WatchUi.View {

    private var _ctrl as MatchController;
    private var _sensorHelper as SensorPageHelper = new SensorPageHelper();
    private var _page as Number = 0;
    private const TOTAL_PAGES = 4;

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

        switch (_page) {
            case 0: _drawPage1(dc, w, h, cx);    break;
            case 1: _sensorHelper.drawDistancePage(dc, w, h, cx, _ctrl.distanceM); break;            
            case 2: _sensorHelper.drawCaloriesPage(dc, w, h, cx, _ctrl.calories); break;
            case 3: _sensorHelper.drawHRPage(dc, w, h, cx, _ctrl.heartRate); break;
        }

        // Page indicator dots
        _sensorHelper.drawPageDots(dc, cx, h - 10, _page, TOTAL_PAGES);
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
   
    function nextPage() as Void {
        _page = (_page + 1) % TOTAL_PAGES;
        WatchUi.requestUpdate();
    }

    function prevPage() as Void {
        _page = (_page - 1 + TOTAL_PAGES) % TOTAL_PAGES;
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