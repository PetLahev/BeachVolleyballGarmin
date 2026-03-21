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
    private var _summaryPage as Number = 0; // 0 = sets/time, 1 = sensors/winner

    function initialize(ctrl as MatchController) {
        View.initialize();
        _ctrl = ctrl;
    }

    function onLayout(dc as Graphics.Dc) as Void { }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(AppColors.COLOR_BG, AppColors.COLOR_BG);
        dc.clear();

        var w  = dc.getWidth();   // 240
        var h  = dc.getHeight();  // 240
        var cx = w / 2;
        var cy = h / 2;

        if (_ctrl.setJustEnded) {
            _drawSetEndBanner(dc, w, h, cx);
            return;
        }
        _drawSetLabel(dc, cx, 8);
        _drawRotatingTime(dc, cx, 30, w);
        _drawSetPips(dc, cx, 64, w);
        _drawServeArc(dc, w, h, cx, cy);
        if (_ctrl.pendingSideChange) {
            _drawChangeSidesIcon(dc, cx, cy);
        } else {
            _drawScore(dc, cx, (h * 30) / 100, w, h);
        }
        _drawHeartRate(dc, cx, h);
    }

    private function _drawSetLabel(dc as Graphics.Dc, cx as Number, y as Number) as Void {
        var setLabel = WatchUi.loadResource(Rez.Strings.SetCapital) as String
            + " " + _ctrl.currentSet + "/" + _ctrl.config.maxSets;
        dc.setColor(AppColors.COLOR_AMBER, AppColors.COLOR_BG);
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
        dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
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
                dc.setColor(AppColors.COLOR_GRAY, AppColors.COLOR_BG);
                dc.fillCircle(px, y, r);
            } else {
                dc.setColor(AppColors.COLOR_GRAY, AppColors.COLOR_BG);
                dc.drawCircle(px, y, r);
            }
        }

        // Team B pips (right of center)
        for (var i = 0; i < setsNeeded; i++) {
            var px = cx + 30 + i * spacing;
            if (i < _ctrl.setsWonB) {
                dc.setColor(AppColors.COLOR_GRAY, AppColors.COLOR_BG);
                dc.fillCircle(px, y, r);
            } else {
                dc.setColor(AppColors.COLOR_GRAY, AppColors.COLOR_BG);
                dc.drawCircle(px, y, r);
            }
        }
    }

    // ── Large score display ────────────────────────────────────────────────
    private function _drawScore(dc as Graphics.Dc, cx as Number, y as Number,w as Number, h as Number) as Void {
        var pA = _ctrl.pointsA.toString();
        var pB = _ctrl.pointsB.toString();

        // ── Team A ─────────────────────────────────────────────────────
        if (_ctrl.teamColorA != -1) {
            dc.setColor(_ctrl.teamColorA, AppColors.COLOR_BG);
            dc.fillRoundedRectangle(cx - 90, y+5, 74, 80, 4);
            var textColorA = (_ctrl.teamColorA == AppColors.COLOR_WHITE || _ctrl.teamColorA == AppColors.COLOR_SERVE_IND) ? AppColors.COLOR_BG : AppColors.COLOR_WHITE;
            // Set text foreground=white, background=team color
            dc.setColor(textColorA, _ctrl.teamColorA);
        } else {
            dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
        }
        // Draw an invisible spacer character to force wider text box
        // Use fixed-width approach — pad single digits with space
        var paddedA = (pA.length() == 1) ? " " + pA + " " : pA;
        dc.drawText(cx - 52, y + 4, Graphics.FONT_NUMBER_HOT, paddedA, Graphics.TEXT_JUSTIFY_CENTER);

        // Divider
        dc.setColor(AppColors.COLOR_GRAY, AppColors.COLOR_BG);
        dc.drawText(cx, y + 26, Graphics.FONT_LARGE, ":", Graphics.TEXT_JUSTIFY_CENTER);

        // TEAM B
        if (_ctrl.teamColorB != -1) {
            dc.setColor(_ctrl.teamColorB, AppColors.COLOR_BG);
            dc.fillRoundedRectangle(cx + 16, y + 5, 74, 80, 4);
            var textColorB = (_ctrl.teamColorB == AppColors.COLOR_WHITE || _ctrl.teamColorB == AppColors.COLOR_SERVE_IND) ? AppColors.COLOR_BG : AppColors.COLOR_WHITE;
            // Use rectangle color as BOTH fg background so text bg fills rectangle
            dc.setColor(textColorB, _ctrl.teamColorB);
        } else {
            dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
        }

        // Draw an invisible spacer character to force wider text box
        // Use fixed-width approach — pad single digits with space
        var paddedB = (pB.length() == 1) ? " " + pB + " " : pB;
        dc.drawText(cx + 52, y + 4, Graphics.FONT_NUMBER_HOT, paddedB, Graphics.TEXT_JUSTIFY_CENTER);

        // Team labels
        dc.setColor(AppColors.COLOR_GRAY, AppColors.COLOR_BG);
        dc.drawText(cx - 50, y + 95, Graphics.FONT_XTINY, WatchUi.loadResource(Rez.Strings.TeamA) as String, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx + 55, y + 95, Graphics.FONT_XTINY, WatchUi.loadResource(Rez.Strings.TeamB) as String, Graphics.TEXT_JUSTIFY_CENTER);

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
            ? ((_ctrl.currentServerA == 1) ? y-30 : y + 86)
            : ((_ctrl.currentServerB == 1) ? y-30 : y + 86);

        dc.setColor(AppColors.COLOR_SERVE_IND, AppColors.COLOR_BG);
        dc.drawText(numX, numY, Graphics.FONT_LARGE, playerNum, justify);
    }

    // ── Change sides icon (replaces score for 1 second) ───────────────────
    private function _drawChangeSidesIcon(dc as Graphics.Dc, cx as Number, cy as Number) as Void {
        dc.setColor(AppColors.COLOR_AMBER, AppColors.COLOR_BG);
        dc.drawText(cx, cy - 60, Graphics.FONT_SMALL,
            WatchUi.loadResource(Rez.Strings.ChangeSide) as String,
            Graphics.TEXT_JUSTIFY_CENTER);

        var icon = WatchUi.loadResource(Rez.Drawables.ChangeSidesIcon) as WatchUi.BitmapResource;
        if (icon != null) {
            var iw = icon.getWidth();
            var ih = icon.getHeight();
            dc.drawBitmap(cx - iw / 2, cy - ih / 2, icon);
        }
    }

    // ── Serve indicator: glowing arc on serving side ───────────────────────
    private function _drawServeArc(dc as Graphics.Dc, w as Number, h as Number, cx as Number, cy as Number) as Void {
        dc.setPenWidth(4);
        dc.setColor(AppColors.COLOR_SERVE_IND, AppColors.COLOR_BG);
        if (_ctrl.serveTeam == 1) {
            dc.drawArc(cx, cy, cx - 10, Graphics.ARC_COUNTER_CLOCKWISE, 155, 205);
        } else {
            dc.drawArc(cx, cy, cx - 10, Graphics.ARC_CLOCKWISE, 25, 335);
        }
        dc.setPenWidth(1);
    }

    // ── Heart rate ────────────────────────────────────────────────
    private function _drawHeartRate(dc as Graphics.Dc, cx as Number, h as Number) as Void {
        var hrStr = (_ctrl.sensors.heartRate > 0) ? _ctrl.sensors.heartRate.toString() + " bpm" : "-- bpm";
        dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
        dc.drawText(cx + 10, h - 46, Graphics.FONT_TINY, hrStr, Graphics.TEXT_JUSTIFY_CENTER);
        var heartImg = WatchUi.loadResource(Rez.Drawables.HeartIcon) as WatchUi.BitmapResource;
        if (heartImg != null) {
            dc.drawBitmap(cx - 55, h - 38, heartImg);
        }
    }

    function nextSummaryPage() as Void {
        _summaryPage = (_summaryPage + 1) % 2;
    }

    function prevSummaryPage() as Void {
        _summaryPage = (_summaryPage - 1 + 2) % 2;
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
        dc.setColor(AppColors.COLOR_AMBER, AppColors.COLOR_BG);
        dc.drawText(cx, h - 55, Graphics.FONT_TINY, winnerStr, Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(AppColors.COLOR_GRAY, AppColors.COLOR_BG);
    }

}
