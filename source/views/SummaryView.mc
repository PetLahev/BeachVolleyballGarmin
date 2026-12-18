// SummaryView.mc
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

class SummaryView extends WatchUi.View {

    private var _ctrl as MatchController;
    private var _sensorHelper as SensorPageHelper;
    private var _page as Number = 0;
    private var _strMatchTime as String;
    private const TOTAL_PAGES = 4;

    function initialize(ctrl as MatchController) {
        View.initialize();
        _ctrl = ctrl;
        _sensorHelper = new SensorPageHelper();
        _strMatchTime = WatchUi.loadResource(Rez.Strings.MatchTimeLabel) as String;
    }

    function onLayout(dc as Graphics.Dc) as Void { }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(AppColors.COLOR_BG, AppColors.COLOR_BG);
        dc.clear();

        var w  = dc.getWidth();
        var h  = dc.getHeight();
        var cx = w / 2;

        switch (_page) {
            case 0: _drawPage1(dc, w, h, cx);    break;
            case 1: _sensorHelper.drawDistancePage(dc, w, h, cx, _ctrl.sensors.distanceM); break;
            case 2: _sensorHelper.drawCaloriesPage(dc, w, h, cx, _ctrl.sensors.calories); break;
            case 3: _sensorHelper.drawHRPage(dc, w, h, cx, _ctrl.sensors.heartRate); break;
        }

        // Page indicator dots
        _sensorHelper.drawPageDots(dc, cx, h - 10, _page, TOTAL_PAGES);
    }

    // ── Page 1: Result + Sets + Time ──────────────────────────────
    private function _drawPage1(dc as Graphics.Dc, w as Number,
                                 h as Number, cx as Number) as Void {

        // ── TOP: Match result (big sets score) ─────────────────────
        var setsCount = _ctrl.setHistory.size();
        var few = setsCount <= 3;
        var fontForFinalScore = few ? Graphics.FONT_NUMBER_HOT : Graphics.FONT_NUMBER_MEDIUM;
        var resultY = AppLayout.SUMMARY_RESULT_Y;
        var scoreOff = AppLayout.SUMMARY_SCORE_OFFSET;
        dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
        dc.drawText(cx - scoreOff, resultY, fontForFinalScore,
            _ctrl.setsWonA.toString(), Graphics.TEXT_JUSTIFY_RIGHT);
        dc.drawText(cx, resultY + (few ? AppLayout.SUMMARY_DASH_Y_FEW : AppLayout.SUMMARY_DASH_Y_MANY),
            Graphics.FONT_LARGE, "-", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx + scoreOff, resultY, fontForFinalScore,
            _ctrl.setsWonB.toString(), Graphics.TEXT_JUSTIFY_LEFT);

        // ── MIDDLE: Set scores ──────────────────────────────────────
        var setsStartY = few ? AppLayout.SUMMARY_SETS_FEW_Y : AppLayout.SUMMARY_SETS_MANY_Y;
        var availableH = (h - AppLayout.SUMMARY_TIME_AREA_H) - setsStartY;
        var rowH = setsCount > 0 ? availableH / setsCount : AppLayout.SUMMARY_ROW_H_MIN;
        if (rowH > AppLayout.SUMMARY_ROW_H_MAX) { rowH = AppLayout.SUMMARY_ROW_H_MAX; }
        if (rowH < AppLayout.SUMMARY_ROW_H_MIN) { rowH = AppLayout.SUMMARY_ROW_H_MIN; }

        var fontForSets = few ? Graphics.FONT_TINY : Graphics.FONT_XTINY;
        dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
        for (var i = 0; i < setsCount; i++) {
            var s = _ctrl.setHistory[i] as SetStats;
            dc.drawText(cx, setsStartY + i * rowH, fontForSets,
                "Set " + (i+1) + ": " + s.pointsTeamA + "-" + s.pointsTeamB +
                " (" + MatchController.formatMs(s.durationMs) + ")",
                Graphics.TEXT_JUSTIFY_CENTER);
        }

        // ── BOTTOM: Total match time ────────────────────────────────
        var lx = AppLayout.SUMMARY_LINE_X;
        dc.setColor(AppColors.COLOR_DIVIDER, AppColors.COLOR_BG);
        dc.drawLine(lx, h - AppLayout.SUMMARY_DIVIDER_FROM_BOT, w - lx, h - AppLayout.SUMMARY_DIVIDER_FROM_BOT);
        dc.setColor(AppColors.COLOR_AMBER, AppColors.COLOR_BG);
        dc.drawText(cx, h - AppLayout.SUMMARY_TIME_FROM_BOT, Graphics.FONT_TINY,
            _strMatchTime +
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

    // START → save the activity and return to the settings screen
    // (view stack: SettingsView → MatchView → SummaryView)
    function onSelect() as Boolean {
        _ctrl.saveSession();
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE); // SummaryView
        WatchUi.popView(WatchUi.SLIDE_DOWN);      // MatchView → SettingsView
        return true;
    }

    // BACK → the match end was a mistake: back to the set-end banner,
    // where BACK once more removes the winning point.
    function onBack() as Boolean {
        _ctrl.reopenMatch();
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }
}
