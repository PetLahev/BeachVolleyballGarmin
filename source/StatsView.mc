// StatsView.mc
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

class StatsView extends WatchUi.View {

    private var _ctrl as MatchController;

    private const COLOR_AMBER  = 0xFFAA00;
    private const COLOR_WHITE  = 0xFFFFFF;
    private const COLOR_GRAY   = 0x888888;
    private const COLOR_GREEN  = 0x00CC44;
    private const COLOR_RED    = 0xFF3333;
    private const COLOR_BG     = 0x000000;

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
        dc.drawText(cx, 14, Graphics.FONT_XTINY,
            WatchUi.loadResource(Rez.Strings.LiveStats) as String,
            Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawLine(20, 34, w - 20, 34);

        // ── 1. Current set score ───────────────────────────────────
        var y = 40;
        dc.setColor(COLOR_WHITE, COLOR_BG);
        dc.drawText(cx, y, Graphics.FONT_SMALL,
            "Set " + _ctrl.currentSet + ":  " + _ctrl.pointsA + " - " + _ctrl.pointsB,
            Graphics.TEXT_JUSTIFY_CENTER);
        y += 36;

        // ── 2. All sets scores ─────────────────────────────────────
        for (var i = 0; i < _ctrl.setHistory.size(); i++) {
            var s = _ctrl.setHistory[i] as SetStats;
            var winMark = (s.winner == 1) ? " >" : "< ";
            dc.setColor(s.winner == 1 ? COLOR_GREEN : COLOR_RED, COLOR_BG);
            dc.drawText(cx, y, Graphics.FONT_XTINY,
                winMark + "Set " + (i+1) + ": " + s.pointsTeamA + " - " + s.pointsTeamB,
                Graphics.TEXT_JUSTIFY_CENTER);
            y += 16;
        }

        // ── Divider ────────────────────────────────────────────────
        dc.setColor(0x333333, COLOR_BG);
        dc.drawLine(20, y + 2, w - 20, y + 2);
        y += 8;

        // ── 3-5. Sensor stats (icon + value on same line) ──────────
        var calStr  = _ctrl.calories.toString() + "kcal";
        var distStr = (_ctrl.distanceM >= 1000.0f)
                    ? ((_ctrl.distanceM / 1000.0f).format("%.1f")) + "km"
                    : _ctrl.distanceM.format("%.0f") + "m";
        var hrStr   = (_ctrl.heartRate > 0) ? _ctrl.heartRate.toString() + "bpm" : "--bpm";

        var heartImg = WatchUi.loadResource(Rez.Drawables.HeartIcon) as WatchUi.BitmapResource;
        var calImg   = WatchUi.loadResource(Rez.Drawables.CaloriesIcon) as WatchUi.BitmapResource;
        var distImg  = WatchUi.loadResource(Rez.Drawables.DistanceIcon) as WatchUi.BitmapResource;

        // Three evenly spaced columns
        var col1 = 44;
        var col2 = cx;
        var col3 = w - 44;

        if (calImg != null)  { dc.drawBitmap(col1 - 18, y, calImg); }
        if (distImg != null) { dc.drawBitmap(col2 - 18, y, distImg); }
        if (heartImg != null){ dc.drawBitmap(col3 - 18, y, heartImg); }

        dc.setColor(COLOR_WHITE, COLOR_BG);
        dc.drawText(col1, y, Graphics.FONT_XTINY, calStr,  Graphics.TEXT_JUSTIFY_LEFT);
        dc.drawText(col2, y, Graphics.FONT_XTINY, distStr, Graphics.TEXT_JUSTIFY_LEFT);
        dc.drawText(col3, y, Graphics.FONT_XTINY, hrStr,   Graphics.TEXT_JUSTIFY_LEFT);

        y += 20;

        // ── Divider ────────────────────────────────────────────────
        dc.setColor(0x333333, COLOR_BG);
        dc.drawLine(20, y + 2, w - 20, y + 2);
        y += 8;

        // ── 6-7. Times ─────────────────────────────────────────────
        _drawLabelValue(dc, cx, y,
            WatchUi.loadResource(Rez.Strings.MatchTimeLabel) as String,
            MatchController.formatMs(_ctrl.elapsedMatchMs()));
        _drawLabelValue(dc, cx, y + 18,
            WatchUi.loadResource(Rez.Strings.SetTimeLabel) as String,
            MatchController.formatMs(_ctrl.elapsedSetMs()));

        // ── Footer ─────────────────────────────────────────────────
        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawText(cx, h - 36, Graphics.FONT_XTINY,
            WatchUi.loadResource(Rez.Strings.BackToReturn) as String,
            Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function _drawStatRow(dc as Graphics.Dc, cx as Number, y as Number,
                                   icon as WatchUi.BitmapResource?, value as String) as Void {
        if (icon != null) {
            dc.drawBitmap(cx - 60, y, icon);
        }
        dc.setColor(COLOR_WHITE, COLOR_BG);
        dc.drawText(cx - 40, y, Graphics.FONT_XTINY, value, Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function _drawLabelValue(dc as Graphics.Dc, cx as Number, y as Number,
                                      label as String, value as String) as Void {
        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawText(cx - 10, y, Graphics.FONT_XTINY, label, Graphics.TEXT_JUSTIFY_RIGHT);
        dc.setColor(COLOR_WHITE, COLOR_BG);
        dc.drawText(cx + 10, y, Graphics.FONT_XTINY, value, Graphics.TEXT_JUSTIFY_LEFT);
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

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }

    function onSelect() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}