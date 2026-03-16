// MatchView.mc
// Primary HUD displayed during an active match on Fenix 7S (240×240 round display)
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;
import Toybox.Math;

class MatchView extends WatchUi.View {

    private var _ctrl as MatchController;

    // Colors
    private const COLOR_BG        = 0x000000; // Graphics.COLOR_BLACK;
    private const COLOR_AMBER     = 0xFFAA00;
    private const COLOR_GREEN     = 0x00CC44;
    private const COLOR_RED       = 0xFF3333;
    private const COLOR_BLUE      = 0x3399FF;
    private const COLOR_WHITE     = 0xFFFFFF; // Graphics.COLOR_WHITE;
    private const COLOR_GRAY      = 0x888888;
    private const COLOR_SERVE_IND = 0xFFFF00; // yellow serve indicator

    function initialize(ctrl as MatchController) {
        View.initialize();
        _ctrl = ctrl;
    }

    function onLayout(dc as Graphics.Dc) as Void { }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(COLOR_BG, COLOR_BG);
        dc.clear();

        var w  = dc.getWidth();   // 240
        var h  = dc.getHeight();  // 240
        var cx = w / 2;

        if (_ctrl.matchFinished) {
            _drawSummary(dc, w, h, cx);
            return;
        }

        if (_ctrl.pendingSideChange) {
            _drawSideChangeAlert(dc, w, h, cx);
            return;
        }

        // ── Row 1 (y≈10): Match timer | Set timer ─────────────────────────
        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawText(10,  10, Graphics.FONT_TINY, "MATCH", Graphics.TEXT_JUSTIFY_LEFT);
        dc.drawText(w-10, 10, Graphics.FONT_TINY, "SET",   Graphics.TEXT_JUSTIFY_RIGHT);

        var matchT = MatchController.formatMs(_ctrl.elapsedMatchMs());
        var setT   = MatchController.formatMs(_ctrl.elapsedSetMs());

        dc.setColor(COLOR_WHITE, COLOR_BG);
        dc.drawText(10,  22, Graphics.FONT_TINY, matchT, Graphics.TEXT_JUSTIFY_LEFT);
        dc.drawText(w-10, 22, Graphics.FONT_TINY, setT,   Graphics.TEXT_JUSTIFY_RIGHT);

        // ── Row 2 (y≈44): Set score ────────────────────────────────────────
        dc.setColor(COLOR_AMBER, COLOR_BG);
        dc.drawText(cx, 44, Graphics.FONT_TINY, "SET " + _ctrl.currentSet + "/" + _ctrl.config.maxSets,
                    Graphics.TEXT_JUSTIFY_CENTER);
        _drawSetPips(dc, cx, 60, _ctrl.setsWonA, _ctrl.setsWonB, _ctrl.config.maxSets);

        // ── Row 3 (y≈80): Main score ───────────────────────────────────────
        _drawScore(dc, cx, 78, w);

        // ── Serve indicator arc ────────────────────────────────────────────
        _drawServeArc(dc, w, h, cx);

        // ── Row 4 (y≈148): Sensor data grid ───────────────────────────────
        _drawSensorRow(dc, cx, 148, w, h);

        // ── Footer: side indicator ─────────────────────────────────────────
        _drawSideIndicator(dc, cx, h - 20);
    }

    // ── Set pip dots (●/○) ─────────────────────────────────────────────────
    private function _drawSetPips(dc as Graphics.Dc, cx as Number, y as Number,
                                   wA as Number, wB as Number, maxSets as Number) as Void {
        var spacing = 14;
        var setsNeed = (maxSets / 2) + 1;
        var totalW = setsNeed * spacing;

        // Team A pips (left)
        for (var i = 0; i < setsNeed; i++) {
            dc.setColor(i < wA ? COLOR_GREEN : COLOR_GRAY, COLOR_BG);
            dc.fillCircle(cx - totalW/2 - 16 - i*spacing, y, 5);
        }
        // Team B pips (right)
        for (var i = 0; i < setsNeed; i++) {
            dc.setColor(i < wB ? COLOR_RED : COLOR_GRAY, COLOR_BG);
            dc.fillCircle(cx + totalW/2 + 16 + i*spacing, y, 5);
        }
    }

    // ── Large score display ────────────────────────────────────────────────
    private function _drawScore(dc as Graphics.Dc, cx as Number, y as Number, w as Number) as Void {
        var pA = _ctrl.pointsA.toString();
        var pB = _ctrl.pointsB.toString();

        // Team A (left side)
        dc.setColor(COLOR_GREEN, COLOR_BG);
        dc.drawText(cx - 30, y, Graphics.FONT_NUMBER_HOT, pA, Graphics.TEXT_JUSTIFY_RIGHT);

        // Divider
        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawText(cx, y + 8, Graphics.FONT_LARGE, ":", Graphics.TEXT_JUSTIFY_CENTER);

        // Team B (right side)
        dc.setColor(COLOR_RED, COLOR_BG);
        dc.drawText(cx + 30, y, Graphics.FONT_NUMBER_HOT, pB, Graphics.TEXT_JUSTIFY_LEFT);

        // Team labels
        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawText(cx - 60, y + 52, Graphics.FONT_TINY, "TEAM A", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx + 60, y + 52, Graphics.FONT_TINY, "TEAM B", Graphics.TEXT_JUSTIFY_CENTER);
    }

    // ── Serve indicator: glowing arc on serving side ───────────────────────
    private function _drawServeArc(dc as Graphics.Dc, w as Number, h as Number, cx as Number) as Void {
        var r = 114;
        dc.setPenWidth(4);
        if (_ctrl.serveTeam == 1) {
            // Left arc = Team A serving
            dc.setColor(COLOR_SERVE_IND, COLOR_BG);
            dc.drawArc(cx, h/2, r, Graphics.ARC_COUNTER_CLOCKWISE, 120, 240);
        } else {
            // Right arc = Team B serving
            dc.setColor(COLOR_SERVE_IND, COLOR_BG);
            dc.drawArc(cx, h/2, r, Graphics.ARC_CLOCKWISE, 120, 240);
        }
        dc.setPenWidth(1);

        // Serve label
        var serveX = (_ctrl.serveTeam == 1) ? 24 : w - 24;
        dc.setColor(COLOR_SERVE_IND, COLOR_BG);
        dc.drawText(serveX, h/2 - 8, Graphics.FONT_TINY, "SRV", Graphics.TEXT_JUSTIFY_CENTER);
    }

    // ── Sensor data row ────────────────────────────────────────────────────
    private function _drawSensorRow(dc as Graphics.Dc, cx as Number, y as Number,
                                     w as Number, h as Number) as Void {
        dc.setPenWidth(1);
        // Horizontal divider above sensor row
        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawLine(30, y - 4, w - 30, y - 4);

        // Heart rate
        var hrStr = (_ctrl.heartRate > 0) ? _ctrl.heartRate.toString() : "--";
        _drawSensorCell(dc, cx/2 - 12, y, "♥", hrStr, "bpm", COLOR_RED);

        // Distance
        var distStr = (_ctrl.distanceM >= 1000.0f)
            ? ((_ctrl.distanceM / 1000.0f).format("%.1f"))
            : _ctrl.distanceM.format("%.0f");
        var distUnit = (_ctrl.distanceM >= 1000.0f) ? "km" : "m";
        _drawSensorCell(dc, cx + 2, y, "↔", distStr, distUnit, COLOR_BLUE);

        // Calories
        var calStr = _ctrl.calories.toString();
        _drawSensorCell(dc, cx + cx/2 + 14, y, "🔥", calStr, "kcal", COLOR_AMBER);
    }

    private function _drawSensorCell(dc as Graphics.Dc, x as Number, y as Number,
                                      icon as String, value as String, unit as String,
                                      color as Number) as Void {
        dc.setColor(color, COLOR_BG);
        dc.drawText(x, y, Graphics.FONT_TINY, icon, Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(COLOR_WHITE, COLOR_BG);
        dc.drawText(x, y + 16, Graphics.FONT_SMALL, value, Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawText(x, y + 34, Graphics.FONT_TINY, unit, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // ── Side indicator at bottom ───────────────────────────────────────────
    private function _drawSideIndicator(dc as Graphics.Dc, cx as Number, y as Number) as Void {
        var sideA = _ctrl.sidesSwapped ? "B→" : "A→";
        var sideB = _ctrl.sidesSwapped ? "←A" : "←B";
        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawText(cx - 50, y, Graphics.FONT_TINY, sideA, Graphics.TEXT_JUSTIFY_RIGHT);
        dc.drawText(cx + 50, y, Graphics.FONT_TINY, sideB, Graphics.TEXT_JUSTIFY_LEFT);
        dc.setColor(0x444444, COLOR_BG);
        dc.drawLine(cx - 48, y + 8, cx + 48, y + 8);
    }

    // ── Side change alert overlay ──────────────────────────────────────────
    private function _drawSideChangeAlert(dc as Graphics.Dc, w as Number, h as Number, cx as Number) as Void {
        dc.setColor(0xFFAA00, COLOR_BG);
        dc.fillRectangle(20, 60, w - 40, h - 120);
        dc.setColor(COLOR_BG, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, 72,  Graphics.FONT_MEDIUM, "CHANGE",  Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx, 100, Graphics.FONT_MEDIUM, "SIDES!",  Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(COLOR_BG, 0x444444);
        dc.drawText(cx, 132, Graphics.FONT_TINY, "Press SELECT", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx, 148, Graphics.FONT_TINY, "to continue", Graphics.TEXT_JUSTIFY_CENTER);
    }

    // ── End-of-match summary ───────────────────────────────────────────────
    private function _drawSummary(dc as Graphics.Dc, w as Number, h as Number, cx as Number) as Void {
        var winner = _ctrl.matchWinner;

        // Background flash
        dc.setColor(winner == 1 ? 0x003300 : 0x330000, COLOR_BG);
        dc.fillCircle(cx, h/2, 120);

        dc.setColor(winner == 1 ? COLOR_GREEN : COLOR_RED, COLOR_BG);
        dc.drawText(cx, 30, Graphics.FONT_MEDIUM,
                    "TEAM " + (winner == 1 ? "A" : "B") + " WINS!",
                    Graphics.TEXT_JUSTIFY_CENTER);

        // Sets
        dc.setColor(COLOR_WHITE, COLOR_BG);
        dc.drawText(cx, 66, Graphics.FONT_SMALL,
                    "Sets: " + _ctrl.setsWonA + " - " + _ctrl.setsWonB,
                    Graphics.TEXT_JUSTIFY_CENTER);

        // Per-set breakdown
        var y = 92;
        for (var i = 0; i < _ctrl.setHistory.size(); i++) {
            var s = _ctrl.setHistory[i] as SetStats;
            var dur = MatchController.formatMs(s.durationMs);
            dc.setColor(COLOR_GRAY, COLOR_BG);
            dc.drawText(cx, y, Graphics.FONT_TINY,
                        "Set " + (i+1) + ": " + s.pointsTeamA + "-" + s.pointsTeamB + "  (" + dur + ")",
                        Graphics.TEXT_JUSTIFY_CENTER);
            y += 18;
        }

        // Match duration
        dc.setColor(COLOR_AMBER, COLOR_BG);
        dc.drawText(cx, y + 4, Graphics.FONT_TINY,
                    "Total: " + MatchController.formatMs(_ctrl.elapsedMatchMs()),
                    Graphics.TEXT_JUSTIFY_CENTER);

        // HR / distance
        y += 22;
        dc.setColor(COLOR_WHITE, COLOR_BG);
        dc.drawText(cx, y, Graphics.FONT_TINY,
                    "❤ " + _ctrl.heartRate + "bpm  " +
                    _ctrl.distanceM.format("%.0f") + "m  " +
                    _ctrl.calories + "kcal",
                    Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawText(cx, h - 22, Graphics.FONT_TINY, "Saved to Garmin Connect", Graphics.TEXT_JUSTIFY_CENTER);
    }
}
