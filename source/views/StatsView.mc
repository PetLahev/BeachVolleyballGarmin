// StatsView.mc
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

class StatsView extends WatchUi.View {

    private var _ctrl  as MatchController;
    private var _sensorHelper as SensorPageHelper = new SensorPageHelper();
    private var _page  as Number = 0;

    private const TOTAL_PAGES = 4;

    function initialize(ctrl as MatchController) {
        View.initialize();
        _ctrl = ctrl;
    }

    function onLayout(dc as Graphics.Dc) as Void { }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(AppColors.COLOR_BG, AppColors.COLOR_BG);
        dc.clear();

        var w  = dc.getWidth();
        var h  = dc.getHeight();
        var cx = w / 2;

        switch (_page) {
            case 0: _drawScorePage(dc, w, h, cx);    break;
            case 1: _sensorHelper.drawDistancePage(dc, w, h, cx, _ctrl.sensors.distanceM); break;
            case 2: _sensorHelper.drawCaloriesPage(dc, w, h, cx, _ctrl.sensors.calories); break;
            case 3: _sensorHelper.drawHRPage(dc, w, h, cx, _ctrl.sensors.heartRate); break;
        }

        _sensorHelper.drawPageDots(dc, cx, h - 10, _page, TOTAL_PAGES);
    }

    // ── Page 1: Score + sets + times ──────────────────────────────
    private function _drawScorePage(dc as Graphics.Dc, w as Number,
                                     h as Number, cx as Number) as Void {
        var y = 14;

        var setsCount = _ctrl.setHistory.size();
        var fontForSets = setsCount <= 3 ? Graphics.FONT_TINY : Graphics.FONT_XTINY;

        // Title
        dc.setColor(AppColors.COLOR_AMBER, AppColors.COLOR_BG);
        dc.drawText(cx, y, Graphics.FONT_XTINY, WatchUi.loadResource(Rez.Strings.LiveStats) as String, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawLine(20, y + 20, w - 20, y + 20);
        y += 26;

        // Current set score
        dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
        dc.drawText(cx, y, Graphics.FONT_SMALL,
            "Set " + _ctrl.currentSet + ":  " +
            _ctrl.pointsA + " - " + _ctrl.pointsB,
            Graphics.TEXT_JUSTIFY_CENTER);
        y += 28;

        // Previous set scores
        for (var i = 0; i < _ctrl.setHistory.size(); i++) {
            var s = _ctrl.setHistory[i] as SetStats;
            dc.setColor(s.winner == 1 ? AppColors.COLOR_GRAY : AppColors.COLOR_GRAY, AppColors.COLOR_BG);
            dc.drawText(cx, y, fontForSets,
                "Set " + (i+1) + ": " + s.pointsTeamA +
                "-" + s.pointsTeamB +
                " (" + MatchController.formatMs(s.durationMs) + ")",
                Graphics.TEXT_JUSTIFY_CENTER);
            y += setsCount <= 3 ? 28 : 18;
        }

        // Divider
        dc.setColor(AppColors.COLOR_DIVIDER, AppColors.COLOR_BG);
        dc.drawLine(20, y + 2, w - 20, y + 2);
        y += 12;

        // Match time + set time
        dc.setColor(AppColors.COLOR_GRAY, AppColors.COLOR_BG);
        dc.drawText(cx - 10, y, Graphics.FONT_XTINY,
            WatchUi.loadResource(Rez.Strings.MatchTime) as String, Graphics.TEXT_JUSTIFY_RIGHT);
        dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
        dc.drawText(cx + 10, y, Graphics.FONT_XTINY,
            MatchController.formatMs(_ctrl.elapsedMatchMs()),
            Graphics.TEXT_JUSTIFY_LEFT);
        y += 16;

        dc.setColor(AppColors.COLOR_GRAY, AppColors.COLOR_BG);
        dc.drawText(cx - 10, y, Graphics.FONT_XTINY,
            "SET:", Graphics.TEXT_JUSTIFY_RIGHT);
        dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
        dc.drawText(cx + 10, y, Graphics.FONT_XTINY,
            MatchController.formatMs(_ctrl.elapsedSetMs()),
            Graphics.TEXT_JUSTIFY_LEFT);

        // Footer
        dc.setColor(AppColors.COLOR_GRAY, AppColors.COLOR_BG);
        dc.drawText(cx, h - 40, Graphics.FONT_XTINY,
            WatchUi.loadResource(Rez.Strings.BackToReturn) as String, Graphics.TEXT_JUSTIFY_CENTER);
    }

    function nextPage() as Void {
        _page = (_page + 1) % TOTAL_PAGES;
        WatchUi.requestUpdate();
    }

    function prevPage() as Void {
        _page = (_page - 1 + TOTAL_PAGES) % TOTAL_PAGES;
        WatchUi.requestUpdate();
    }
}

class StatsDelegate extends WatchUi.BehaviorDelegate {

    private var _view as StatsView;
    private var _ctrl as MatchController;

    function initialize(view as StatsView, ctrl as MatchController) {
        BehaviorDelegate.initialize();
        _view = view;
        _ctrl = ctrl;
    }

    function onNextPage() as Boolean {
        _view.nextPage();
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.prevPage();
        return true;
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }

    function onSelect() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}
