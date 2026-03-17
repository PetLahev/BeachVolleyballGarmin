// MatchView.mc
// Primary HUD displayed during an active match on Fenix 7S (240×240 round display)
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;
import Toybox.System;

class MatchView extends WatchUi.View {

    private var _ctrl as MatchController;
    private var _showSetTime as Boolean = false;
    private var _timeToggleCount as Number = 0;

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
        var cy = h / 2;

        if (_ctrl.matchFinished) {
            _drawSummary(dc, w, h, cx);
            return;
        }

        if (_ctrl.setJustEnded) {
            _drawSetEndBanner(dc, w, h, cx);
            return;
        }
        _drawSetLabel(dc, cx, 8);
        _drawRotatingTime(dc, cx, 30, w);
        _drawSetPips(dc, cx, 64, w);
        _drawServeArc(dc, w, h, cx, cy);        
        _drawScore(dc, cx, (h * 30) / 100, w, h);
        _drawHeartRate(dc, cx, h);       
    }

    private function _drawSetLabel(dc as Graphics.Dc, cx as Number, y as Number) as Void {
        var setLabel = (_ctrl.pendingSideChange && (_ctrl.tickCount % 2 == 0))
            ? WatchUi.loadResource(Rez.Strings.ChangeSide) as String
            : WatchUi.loadResource(Rez.Strings.SetCapital) as String
            + " " + _ctrl.currentSet + "/" + _ctrl.config.maxSets;
        dc.setColor(_ctrl.pendingSideChange ? COLOR_RED : COLOR_AMBER, COLOR_BG);
        dc.drawText(cx, y, Graphics.FONT_TINY, setLabel, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // ── Rotating time: real time → set time → match time ──────────
    private function _drawRotatingTime(dc as Graphics.Dc, cx as Number, y as Number, w as Number) as Void {
        var phase = (_ctrl.tickCount / 3) % 3; // switch every 3 seconds
        var timeStr = "";
        var label   = "";

        if (phase == 0) {
            // Real time of day
            var ct = System.getClockTime();
            timeStr = ct.hour.format("%02d") + ":" + ct.min.format("%02d") + ":" + ct.sec.format("%02d");
        } else if (phase == 1) {
            timeStr = MatchController.formatMs(_ctrl.elapsedSetMs());            
        } else {
            timeStr = MatchController.formatMs(_ctrl.elapsedMatchMs());            
        }
        dc.setColor(COLOR_WHITE, COLOR_BG);
        dc.drawText(cx, y, Graphics.FONT_TINY, timeStr, Graphics.TEXT_JUSTIFY_CENTER);
    }


    // ── Set pip dots (●/○) ─────────────────────────────────────────────────
    private function _drawSetPips(dc as Graphics.Dc, cx as Number,
                                   y as Number, w as Number) as Void {
        var setsNeeded = (_ctrl.config.maxSets / 2) + 1;
        var spacing = 18;
        var r = 7; // bigger radius

        // Team A pips (left of center)
        for (var i = 0; i < setsNeeded; i++) {
            var px = cx - 30 - i * spacing;
            if (i < _ctrl.setsWonA) {
                dc.setColor(COLOR_GREEN, COLOR_BG);
                dc.fillCircle(px, y, r);
            } else {
                dc.setColor(COLOR_GRAY, COLOR_BG);
                dc.drawCircle(px, y, r);
            }
        }

        // Team B pips (right of center)
        for (var i = 0; i < setsNeeded; i++) {
            var px = cx + 30 + i * spacing;
            if (i < _ctrl.setsWonB) {
                dc.setColor(COLOR_RED, COLOR_BG);
                dc.fillCircle(px, y, r);
            } else {
                dc.setColor(COLOR_GRAY, COLOR_BG);
                dc.drawCircle(px, y, r);
            }
        }
    }

    // ── Large score display ────────────────────────────────────────────────
    private function _drawScore(dc as Graphics.Dc, cx as Number, y as Number,w as Number, h as Number) as Void {
        var pA = _ctrl.pointsA.toString();
        var pB = _ctrl.pointsB.toString();

        // Team A (left side)
        dc.setColor(COLOR_GREEN, COLOR_BG);
        dc.drawText(cx - 10, y, Graphics.FONT_NUMBER_HOT, pA, Graphics.TEXT_JUSTIFY_RIGHT);

        // Divider
        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawText(cx, y + 26, Graphics.FONT_LARGE, ":", Graphics.TEXT_JUSTIFY_CENTER);

        // Team B (right side)
        dc.setColor(COLOR_RED, COLOR_BG);
        dc.drawText(cx + 10, y, Graphics.FONT_NUMBER_HOT, pB, Graphics.TEXT_JUSTIFY_LEFT);

        // Team labels
        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawText(cx - 50, y + 80, Graphics.FONT_XTINY, WatchUi.loadResource(Rez.Strings.TeamA) as String, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx + 55, y + 80, Graphics.FONT_XTINY, WatchUi.loadResource(Rez.Strings.TeamB) as String, Graphics.TEXT_JUSTIFY_CENTER);

        // ── Serving player number at score corners ─────────────────
        var playerNum = (_ctrl.serveTeam == 1)
            ? _ctrl.currentServerA.toString()
            : _ctrl.currentServerB.toString();

        // Push to screen edge — x=8 for left, x=w-8 for right
        var numX = (_ctrl.serveTeam == 1) ? 22 : w - 22;
        var justify = (_ctrl.serveTeam == 1)
            ? Graphics.TEXT_JUSTIFY_LEFT
            : Graphics.TEXT_JUSTIFY_RIGHT;

        // Player 1 = top of score, Player 2 = bottom of score
        var numY = (_ctrl.serveTeam == 1)
            ? ((_ctrl.currentServerA == 1) ? y : y + 56)
            : ((_ctrl.currentServerB == 1) ? y : y + 56);

        dc.setColor(COLOR_SERVE_IND, COLOR_BG);
        dc.drawText(numX, numY, Graphics.FONT_LARGE, playerNum, justify);
    }

    // ── Serve indicator: glowing arc on serving side ───────────────────────
    private function _drawServeArc(dc as Graphics.Dc, w as Number, h as Number, cx as Number, cy as Number) as Void {      
        dc.setPenWidth(4);
        dc.setColor(COLOR_SERVE_IND, COLOR_BG);
        if (_ctrl.serveTeam == 1) {
            dc.drawArc(cx, cy, cx - 10, Graphics.ARC_COUNTER_CLOCKWISE, 155, 205);
        } else {
            dc.drawArc(cx, cy, cx - 10, Graphics.ARC_CLOCKWISE, 25, 335);
        }
        dc.setPenWidth(1);
    }

    // ── Heart rate ────────────────────────────────────────────────
    private function _drawHeartRate(dc as Graphics.Dc, cx as Number, h as Number) as Void {
        var hrStr = (_ctrl.heartRate > 0) ? _ctrl.heartRate.toString() + " bpm" : "-- bpm";
        dc.setColor(COLOR_WHITE, COLOR_BG);
        dc.drawText(cx + 10, h - 46, Graphics.FONT_TINY, hrStr, Graphics.TEXT_JUSTIFY_CENTER);
        var heartImg = WatchUi.loadResource(Rez.Drawables.HeartIcon) as WatchUi.BitmapResource;
        if (heartImg != null) {
            dc.drawBitmap(cx - 55, h - 38, heartImg);
        }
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

        // ── 1. All sets scores + duration ─────────────────────────────
        var y = 16;
        for (var i = 0; i < _ctrl.setHistory.size(); i++) {
            var s = _ctrl.setHistory[i] as SetStats;
            var dur = MatchController.formatMs(s.durationMs);
            var color = (s.winner == 1) ? COLOR_GREEN : COLOR_RED;
            dc.setColor(color, COLOR_BG);
            dc.drawText(cx, y, Graphics.FONT_XTINY,
                "Set " + (i+1) + ":  " + s.pointsTeamA + " - " + s.pointsTeamB + "  (" + dur + ")",
                Graphics.TEXT_JUSTIFY_CENTER);
            y += 18;
        }

        // ── Divider ────────────────────────────────────────────────────
        dc.setColor(0x333333, COLOR_BG);
        dc.drawLine(20, y+2, w - 20, y);
        y += 6;

        // ── 2. Total match time ────────────────────────────────────────
        dc.setColor(COLOR_AMBER, COLOR_BG);
        dc.drawText(cx, y, Graphics.FONT_XTINY,
            WatchUi.loadResource(Rez.Strings.MatchTime) as String + MatchController.formatMs(_ctrl.elapsedMatchMs()),
            Graphics.TEXT_JUSTIFY_CENTER);
        y += 18;

        // ── 3. Final sets score ────────────────────────────────────────
        dc.setColor(COLOR_WHITE, COLOR_BG);
        dc.drawText(cx, y, Graphics.FONT_SMALL,
            _ctrl.setsWonA.toString() + " : " + _ctrl.setsWonB.toString(),
            Graphics.TEXT_JUSTIFY_CENTER);
        y += 26;

        // ── Divider ────────────────────────────────────────────────────
        dc.setColor(0x333333, COLOR_BG);
        dc.drawLine(20, y, w - 20, y);
        y += 8;

        // ── 4-6. Sensor stats on one row ──────────────────────────────────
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

        y += 25;

        // ── 7. Winner announcement at bottom ──────────────────────────
        var winColor = (_ctrl.matchWinner == 1) ? COLOR_GREEN : COLOR_RED;
        var winStr = (_ctrl.matchWinner == 1)
            ? WatchUi.loadResource(Rez.Strings.TeamAWinsMatch) as String
            : WatchUi.loadResource(Rez.Strings.TeamBWinsMatch) as String;
        dc.setColor(winColor, COLOR_BG);
        dc.drawText(cx, y, Graphics.FONT_XTINY, winStr, Graphics.TEXT_JUSTIFY_CENTER);

        // ── Saved to Garmin ────────────────────────────────────────────
        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawText(cx, h - 60, Graphics.FONT_XTINY,
            WatchUi.loadResource(Rez.Strings.SavedToGarmin) as String,
            Graphics.TEXT_JUSTIFY_CENTER);
    }

    function onTimerTick() as Void {
        _timeToggleCount++;
        // Every 10 seconds switch to set time for 2 seconds
        // Timer ticks every 1s, so: show set time on counts 10 and 11, then back
        var mod = _timeToggleCount % 12;
        _showSetTime = (mod == 10 || mod == 11);
        WatchUi.requestUpdate();
    }

    private function _drawSetEndBanner(dc as Graphics.Dc, w as Number,
                                        h as Number, cx as Number) as Void {
        // Same layout as match view
        _drawSetLabel(dc, cx, 8);
        _drawSetPips(dc, cx, 64, w);
        _drawScore(dc, cx, (h * 30) / 100, w, h);

        // Banner text at bottom
        var winnerStr = (_ctrl.setJustEndedWinner == 1)
            ? WatchUi.loadResource(Rez.Strings.TeamAWins) as String
            : WatchUi.loadResource(Rez.Strings.TeamBWins) as String;
        dc.setColor(COLOR_AMBER, COLOR_BG);
        dc.drawText(cx, h - 52, Graphics.FONT_TINY, winnerStr, Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawText(cx, h - 30, Graphics.FONT_TINY,
            WatchUi.loadResource(Rez.Strings.ContinueHint) as String,
            Graphics.TEXT_JUSTIFY_CENTER);
    }

}
