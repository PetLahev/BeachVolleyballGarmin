// StatsView.mc
// Detailed mid-match stats screen (push on SELECT during match)
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

class StatsView extends WatchUi.View {

    private var _ctrl as MatchController;

    function initialize(ctrl as MatchController) {
        View.initialize();
        _ctrl = ctrl;
    }

    function onLayout(dc as Graphics.Dc) as Void { }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var w  = dc.getWidth();
        var h  = dc.getHeight();
        var cx = w / 2;

        // Title
        dc.setColor(0xFFAA00, Graphics.COLOR_BLACK);
        dc.drawText(cx, 10, Graphics.FONT_SMALL, "LIVE STATS", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawLine(20, 32, w - 20, 32);

        // Current set summary
        var y = 40;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawText(cx, y, Graphics.FONT_SMALL,
                    "Set " + _ctrl.currentSet + ":  " + _ctrl.pointsA + " - " + _ctrl.pointsB,
                    Graphics.TEXT_JUSTIFY_CENTER);
        y += 22;

        // Set history
        for (var i = 0; i < _ctrl.setHistory.size(); i++) {
            var s = _ctrl.setHistory[i] as SetStats;
            var winStr = (s.winner == 1) ? " ✔A" : " ✔B";
            dc.setColor(0xAAAAAA, Graphics.COLOR_BLACK);
            dc.drawText(cx, y, Graphics.FONT_TINY,
                        "Set " + (i+1) + ": " + s.pointsTeamA + "-" + s.pointsTeamB + winStr +
                        "  " + MatchController.formatMs(s.durationMs),
                        Graphics.TEXT_JUSTIFY_CENTER);
            y += 18;
        }

        // Divider
        y += 4;
        dc.setColor(0x444444, Graphics.COLOR_BLACK);
        dc.drawLine(20, y, w - 20, y);
        y += 8;

        // Sensor stats
        var items = [
            ["❤  Heart Rate", _ctrl.heartRate > 0 ? _ctrl.heartRate.toString() + " bpm" : "-- bpm"],
            ["↔  Distance",   _ctrl.distanceM.format("%.0f") + " m"],
            ["🔥 Calories",   _ctrl.calories.toString() + " kcal"],
            ["⏱  Match Time", MatchController.formatMs(_ctrl.elapsedMatchMs())],
            ["⏱  Set Time",   MatchController.formatMs(_ctrl.elapsedSetMs())]
        ];

        for (var i = 0; i < items.size(); i++) {
            var row = items[i] as Array<String>;
            dc.setColor(0x888888, Graphics.COLOR_BLACK);
            dc.drawText(16, y, Graphics.FONT_TINY, row[0], Graphics.TEXT_JUSTIFY_LEFT);
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
            dc.drawText(w - 16, y, Graphics.FONT_TINY, row[1], Graphics.TEXT_JUSTIFY_RIGHT);
            y += 18;
        }

        // Footer
        dc.setColor(0x444444, Graphics.COLOR_BLACK);
        dc.drawText(cx, h - 18, Graphics.FONT_TINY, "BACK to return", Graphics.TEXT_JUSTIFY_CENTER);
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
