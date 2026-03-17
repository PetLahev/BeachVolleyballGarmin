// MatchView.mc
// Primary HUD displayed during an active match on Fenix 7S (240×240 round display)
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;
import Toybox.Math;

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

        if (_ctrl.matchFinished) {
            _drawSummary(dc, w, h, cx);
            return;
        }

        if (_ctrl.setJustEnded) {
            _drawSetEndBanner(dc, w, h, cx);
            return;
        }

        // ── Row 1: Set X/Y centered at top ────────────────────────────────
        var setLabel = (_ctrl.pendingSideChange && (_ctrl.tickCount % 2 == 0))
                        ? WatchUi.loadResource(Rez.Strings.ChangeSide) as String
                        : "SET " + _ctrl.currentSet + "/" + _ctrl.config.maxSets;
        dc.setColor(_ctrl.pendingSideChange ? COLOR_RED : COLOR_AMBER, COLOR_BG);
        dc.drawText(cx, 10, Graphics.FONT_TINY, setLabel, Graphics.TEXT_JUSTIFY_CENTER);

        // ── Row 2: Single timer, alternates every 10s ─────────────────────
        var mod = _ctrl.tickCount % 12;
        var showingSet = (mod == 10 || mod == 11);
        var timeStr = showingSet
                        ? "S: " + MatchController.formatMs(_ctrl.elapsedSetMs())
                        : "M: " + MatchController.formatMs(_ctrl.elapsedMatchMs());

        dc.setColor(showingSet ? COLOR_AMBER : COLOR_GRAY, COLOR_BG);
        dc.drawText(cx, 35, Graphics.FONT_XTINY, timeStr, Graphics.TEXT_JUSTIFY_CENTER);
        
        // ── Row 3: Set pips ────────────────────────────────────────────────
        _drawSetPips(dc, cx, 67, _ctrl.setsWonA, _ctrl.setsWonB, _ctrl.config.maxSets);

        // ── Row 4 (y≈80): Main score ───────────────────────────────────────
        _drawScore(dc, cx, 78, w);

        // ── Serve indicator arc ────────────────────────────────────────────
        _drawServeArc(dc, w, h, cx);
        
        // ── Row 5: Timers below set label ─────────────────────────────────
        // ── Heart rate at bottom ───────────────────────────────────────────        
        var hrStr = (_ctrl.heartRate > 0) ? _ctrl.heartRate.toString() + " bpm" : "-- bpm";
        dc.setColor(COLOR_WHITE, COLOR_BG);
        dc.drawText(cx + 10, h - 50, Graphics.FONT_TINY, hrStr, Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(COLOR_RED, COLOR_BG);
        var heartImg = WatchUi.loadResource(Rez.Drawables.HeartIcon) as WatchUi.BitmapResource;
        if (heartImg != null) {
            dc.drawBitmap(cx - 43, h - 43, heartImg);
        } else {
            // Fallback — draw red HR text so we know image failed to load
            dc.setColor(COLOR_RED, COLOR_BG);
            dc.drawText(cx - 48, h - 50, Graphics.FONT_TINY, "HR", Graphics.TEXT_JUSTIFY_LEFT);
        }
        // ── Footer: side indicator ─────────────────────────────────────────
        // _drawSideIndicator(dc, cx, h - 60);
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
    }

    // ── Serve indicator: glowing arc on serving side ───────────────────────
    private function _drawServeArc(dc as Graphics.Dc, w as Number, h as Number, cx as Number) as Void {
        var r = 114;
        var playerLabel = WatchUi.loadResource(Rez.Strings.PlayerAbrv) as String + (_ctrl.serveTeam == 1 ? _ctrl.currentServerA : _ctrl.currentServerB).toString();
        dc.setPenWidth(4);
        if (_ctrl.serveTeam == 1) {
            dc.setColor(COLOR_SERVE_IND, COLOR_BG);
            dc.drawArc(cx, h/2, r, Graphics.ARC_COUNTER_CLOCKWISE, 150, 210);
        } else {
            dc.setColor(COLOR_SERVE_IND, COLOR_BG);
            dc.drawArc(cx, h/2, r, Graphics.ARC_CLOCKWISE, 30, 330);
        }
        dc.setPenWidth(1);

        var serveX = (_ctrl.serveTeam == 1) ? 24 : w - 24;
        dc.setColor(COLOR_SERVE_IND, COLOR_BG);
        dc.drawText(serveX, h/2 - 8, Graphics.FONT_TINY, playerLabel, Graphics.TEXT_JUSTIFY_CENTER);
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

    private function _drawSetEndBanner(dc as Graphics.Dc, w as Number, h as Number, cx as Number) as Void {
        // Still draw the score underneath so it's visible
        _drawScore(dc, cx, 78, w);
        _drawSetPips(dc, cx, 46, _ctrl.setsWonA, _ctrl.setsWonB, _ctrl.config.maxSets);

        // Semi-transparent banner at bottom
        dc.setColor(COLOR_AMBER, COLOR_BG);
        dc.drawText(cx, 10, Graphics.FONT_TINY,
            "SET " + (_ctrl.currentSet) + " " + WatchUi.loadResource(Rez.Strings.OverCapital) as String,
            Graphics.TEXT_JUSTIFY_CENTER);

        var winnerStr = (_ctrl.setJustEndedWinner == 1) ? WatchUi.loadResource(Rez.Strings.TeamAWins) as String : WatchUi.loadResource(Rez.Strings.TeamBWins) as String;
        dc.setColor(COLOR_WHITE, COLOR_BG);
        dc.drawText(cx, h - 50, Graphics.FONT_XTINY, winnerStr, Graphics.TEXT_JUSTIFY_CENTER);        
    }

}
