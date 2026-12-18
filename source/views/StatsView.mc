// StatsView.mc
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

class StatsView extends WatchUi.View {

    private var _ctrl  as MatchController;
    private var _sensorHelper as SensorPageHelper;
    private var _page  as Number = 0;

    // Loaded once: the view is redrawn every second
    private var _strMatchTime as String;
    private var _strSetTime   as String;
    private var _strBack      as String;

    private const TOTAL_PAGES = 4;

    function initialize(ctrl as MatchController) {
        View.initialize();
        _ctrl = ctrl;
        _sensorHelper = new SensorPageHelper();
        _strMatchTime = WatchUi.loadResource(Rez.Strings.MatchTime) as String;
        _strSetTime   = WatchUi.loadResource(Rez.Strings.SetTime) as String;
        _strBack      = WatchUi.loadResource(Rez.Strings.BackToReturn) as String;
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

    // ── Page 1: Clock + score + sets + times ──────────────────────
    private function _drawScorePage(dc as Graphics.Dc, w as Number,
                                     h as Number, cx as Number) as Void {
        var lx = AppLayout.STATS_LINE_X;
        var toff = AppLayout.STATS_TIME_OFFSET;

        var setsCount = _ctrl.setHistory.size();
        var fontForSets = setsCount <= 3 ? Graphics.FONT_TINY : Graphics.FONT_XTINY;

        // Time of day first: it's what you most often need between rallies.
        // Sits in the old "LIVE STATS" title slot, a little higher and larger.
        var clockY = AppLayout.STATS_TITLE_Y - 4;
        var lineY  = clockY + dc.getFontHeight(Graphics.FONT_TINY);
        dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
        dc.drawText(cx, clockY, Graphics.FONT_TINY, MatchController.formatClock(false), Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(AppColors.COLOR_AMBER, AppColors.COLOR_BG);
        dc.drawLine(lx, lineY, w - lx, lineY);
        var y = lineY + (AppLayout.STATS_TITLE_STEP - AppLayout.STATS_TITLE_LINE_PAD);

        // Current set score
        dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
        dc.drawText(cx, y, Graphics.FONT_SMALL,
            "Set " + _ctrl.currentSet + ":  " +
            _ctrl.pointsA + " - " + _ctrl.pointsB,
            Graphics.TEXT_JUSTIFY_CENTER);
        y += AppLayout.STATS_SCORE_STEP;

        // Previous set scores
        var rowFew  = AppLayout.STATS_SET_ROW_FEW;
        var rowMany = AppLayout.STATS_SET_ROW_MANY;
        for (var i = 0; i < setsCount; i++) {
            var s = _ctrl.setHistory[i] as SetStats;
            dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
            dc.drawText(cx, y, fontForSets,
                "Set " + (i+1) + ": " + s.pointsTeamA +
                "-" + s.pointsTeamB +
                " (" + MatchController.formatMs(s.durationMs) + ")",
                Graphics.TEXT_JUSTIFY_CENTER);
            y += setsCount <= 3 ? rowFew : rowMany;
        }

        // Divider
        dc.setColor(AppColors.COLOR_DIVIDER, AppColors.COLOR_BG);
        dc.drawLine(lx, y + AppLayout.STATS_DIVIDER_PAD, w - lx, y + AppLayout.STATS_DIVIDER_PAD);
        y += AppLayout.STATS_DIVIDER_STEP;

        // Match time + set time
        dc.setColor(AppColors.COLOR_GRAY, AppColors.COLOR_BG);
        dc.drawText(cx - toff, y, Graphics.FONT_XTINY, _strMatchTime, Graphics.TEXT_JUSTIFY_RIGHT);
        dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
        dc.drawText(cx + toff, y, Graphics.FONT_XTINY,
            MatchController.formatMs(_ctrl.elapsedMatchMs()),
            Graphics.TEXT_JUSTIFY_LEFT);
        y += AppLayout.STATS_TIME_STEP;

        dc.setColor(AppColors.COLOR_GRAY, AppColors.COLOR_BG);
        dc.drawText(cx - toff, y, Graphics.FONT_XTINY, _strSetTime, Graphics.TEXT_JUSTIFY_RIGHT);
        dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
        dc.drawText(cx + toff, y, Graphics.FONT_XTINY,
            MatchController.formatMs(_ctrl.elapsedSetMs()),
            Graphics.TEXT_JUSTIFY_LEFT);

        // Footer
        dc.setColor(AppColors.COLOR_GRAY, AppColors.COLOR_BG);
        dc.drawText(cx, h - AppLayout.STATS_FOOTER_FROM_BOT, Graphics.FONT_XTINY, _strBack, Graphics.TEXT_JUSTIFY_CENTER);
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

    function initialize(view as StatsView) {
        BehaviorDelegate.initialize();
        _view = view;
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
