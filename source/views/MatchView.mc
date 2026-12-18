// MatchView.mc
// Primary HUD displayed during an active match
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;
import Toybox.System;

class MatchView extends WatchUi.View {

    private var _ctrl as MatchController;

    // Loaded once: onUpdate runs every second during a match
    private var _heartIcon      as WatchUi.BitmapResource;
    private var _changeSideIcon as WatchUi.BitmapResource;
    private var _strSet         as String;
    private var _strTeamA       as String;
    private var _strTeamB       as String;
    private var _strChangeSide  as String;
    private var _strSetEndHint  as String;
    private var _strWinsSet     as Array<String>; // [team A, team B]
    private var _strWinsMatch   as Array<String>; // [team A, team B]

    function initialize(ctrl as MatchController) {
        View.initialize();
        _ctrl = ctrl;
        _heartIcon      = WatchUi.loadResource(Rez.Drawables.HeartIcon) as WatchUi.BitmapResource;
        _changeSideIcon = WatchUi.loadResource(Rez.Drawables.ChangeSidesIcon) as WatchUi.BitmapResource;
        _strSet         = WatchUi.loadResource(Rez.Strings.SetCapital) as String;
        _strTeamA       = WatchUi.loadResource(Rez.Strings.TeamA) as String;
        _strTeamB       = WatchUi.loadResource(Rez.Strings.TeamB) as String;
        _strChangeSide  = WatchUi.loadResource(Rez.Strings.ChangeSide) as String;
        _strSetEndHint  = WatchUi.loadResource(Rez.Strings.SetEndHint) as String;
        _strWinsSet     = [WatchUi.loadResource(Rez.Strings.TeamAWins) as String,
                           WatchUi.loadResource(Rez.Strings.TeamBWins) as String];
        _strWinsMatch   = [WatchUi.loadResource(Rez.Strings.TeamAWinsMatch) as String,
                           WatchUi.loadResource(Rez.Strings.TeamBWinsMatch) as String];
    }

    function onLayout(dc as Graphics.Dc) as Void { }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(AppColors.COLOR_BG, AppColors.COLOR_BG);
        dc.clear();

        var w  = dc.getWidth();
        var h  = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;

        if (_ctrl.setJustEnded) {
            _drawSetEndBanner(dc, w, h, cx);
            return;
        }
        _drawSetLabel(dc, cx);
        _drawRotatingTime(dc, cx, w);
        _drawSetPips(dc, cx, w);
        _drawServeArc(dc, w, h, cx, cy);
        if (_ctrl.pendingSideChange) {
            _drawChangeSidesIcon(dc, cx, cy);
        } else {
            _drawScore(dc, cx, (h * 30) / 100, w, h);
        }
        _drawHeartRate(dc, cx, h);
    }

    private function _drawSetLabel(dc as Graphics.Dc, cx as Number) as Void {
        var setLabel = _strSet + " " + _ctrl.currentSet + "/" + _ctrl.config.maxSets;
        dc.setColor(AppColors.COLOR_AMBER, AppColors.COLOR_BG);
        dc.drawText(cx, AppLayout.MATCH_SET_LABEL_Y, Graphics.FONT_TINY, setLabel, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // ── Rotating time: real time → set time → match time ──────────
    private function _drawRotatingTime(dc as Graphics.Dc, cx as Number, w as Number) as Void {
        var phase = (_ctrl.tickCount / 3) % 3; // switch every 3 seconds
        var timeStr = "";

        if (phase == 0) {
            timeStr = MatchController.formatClock(true);
        } else if (phase == 1) {
            timeStr = MatchController.formatMs(_ctrl.elapsedSetMs());
        } else {
            timeStr = MatchController.formatMs(_ctrl.elapsedMatchMs());
        }
        dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
        dc.drawText(cx, AppLayout.MATCH_TIME_Y, Graphics.FONT_TINY, timeStr, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // ── Set pip dots (●/○) ─────────────────────────────────────────────────
    private function _drawSetPips(dc as Graphics.Dc, cx as Number, w as Number) as Void {
        var setsNeeded = _ctrl.setsNeededToWin();
        dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
        dc.setPenWidth(2);
        for (var i = 0; i < setsNeeded; i++) {
            _drawPip(dc, cx - 30 - i * AppLayout.MATCH_PIPS_SPACING, i < _ctrl.setsWonA); // Team A, left
            _drawPip(dc, cx + 30 + i * AppLayout.MATCH_PIPS_SPACING, i < _ctrl.setsWonB); // Team B, right
        }
        dc.setPenWidth(1);
    }

    private function _drawPip(dc as Graphics.Dc, x as Number, won as Boolean) as Void {
        if (won) {
            dc.fillCircle(x, AppLayout.MATCH_PIPS_Y, AppLayout.MATCH_PIPS_R);
        } else {
            dc.drawCircle(x, AppLayout.MATCH_PIPS_Y, AppLayout.MATCH_PIPS_R);
        }
    }

    // ── Large score display ────────────────────────────────────────────────
    private function _drawScore(dc as Graphics.Dc, cx as Number, y as Number, w as Number, h as Number) as Void {
        var pA = _ctrl.pointsA.toString();
        var pB = _ctrl.pointsB.toString();

        // ── Team A ─────────────────────────────────────────────────────
        if (_ctrl.teamColorA != -1) {
            dc.setColor(_ctrl.teamColorA, AppColors.COLOR_BG);
            dc.fillRoundedRectangle(cx + AppLayout.MATCH_SCORE_BOX_L_X, y + AppLayout.MATCH_SCORE_BOX_Y_PAD,
                AppLayout.MATCH_SCORE_BOX_W, AppLayout.MATCH_SCORE_BOX_H, AppLayout.MATCH_SCORE_BOX_RADIUS);
            dc.setColor(AppColors.textColorOn(_ctrl.teamColorA), _ctrl.teamColorA);
        } else {
            dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
        }
        dc.drawText(cx + AppLayout.MATCH_SCORE_TEXT_L_X, y + AppLayout.MATCH_SCORE_TEXT_Y_PAD,
            Graphics.FONT_NUMBER_HOT, pA, Graphics.TEXT_JUSTIFY_CENTER);

        // Divider
        dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
        dc.drawText(cx, y + AppLayout.MATCH_SCORE_COLON_Y_PAD, Graphics.FONT_LARGE, ":", Graphics.TEXT_JUSTIFY_CENTER);

        // ── Team B ─────────────────────────────────────────────────────
        if (_ctrl.teamColorB != -1) {
            dc.setColor(_ctrl.teamColorB, AppColors.COLOR_BG);
            dc.fillRoundedRectangle(cx + AppLayout.MATCH_SCORE_BOX_R_X, y + AppLayout.MATCH_SCORE_BOX_Y_PAD,
                AppLayout.MATCH_SCORE_BOX_W, AppLayout.MATCH_SCORE_BOX_H, AppLayout.MATCH_SCORE_BOX_RADIUS);
            dc.setColor(AppColors.textColorOn(_ctrl.teamColorB), _ctrl.teamColorB);
        } else {
            dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
        }
        dc.drawText(cx + AppLayout.MATCH_SCORE_TEXT_R_X, y + AppLayout.MATCH_SCORE_TEXT_Y_PAD,
            Graphics.FONT_NUMBER_HOT, pB, Graphics.TEXT_JUSTIFY_CENTER);

        // Team labels
        dc.setColor(AppColors.COLOR_GRAY, AppColors.COLOR_BG);
        dc.drawText(cx + AppLayout.MATCH_SCORE_LABEL_L_X, y + AppLayout.MATCH_SCORE_LABEL_Y_PAD,
            Graphics.FONT_XTINY, _strTeamA, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx + AppLayout.MATCH_SCORE_LABEL_R_X, y + AppLayout.MATCH_SCORE_LABEL_Y_PAD,
            Graphics.FONT_XTINY, _strTeamB, Graphics.TEXT_JUSTIFY_CENTER);

        // ── Serving player number at score corners ─────────────────
        var playerNum = (_ctrl.serveTeam == 1)
            ? _ctrl.currentServerA.toString()
            : _ctrl.currentServerB.toString();

        var numX = (_ctrl.serveTeam == 1) ? AppLayout.MATCH_PLAYER_NUM_X : w - AppLayout.MATCH_PLAYER_NUM_X;
        var justify = (_ctrl.serveTeam == 1)
            ? Graphics.TEXT_JUSTIFY_LEFT
            : Graphics.TEXT_JUSTIFY_RIGHT;

        var numY = (_ctrl.serveTeam == 1)
            ? ((_ctrl.currentServerA == 1) ? y + AppLayout.MATCH_PLAYER_NUM_TOP : y + AppLayout.MATCH_PLAYER_NUM_BOT)
            : ((_ctrl.currentServerB == 1) ? y + AppLayout.MATCH_PLAYER_NUM_TOP : y + AppLayout.MATCH_PLAYER_NUM_BOT);

        dc.setColor(AppColors.COLOR_SERVE_IND, AppColors.COLOR_BG);
        dc.drawText(numX, numY, Graphics.FONT_LARGE, playerNum, justify);
    }

    // ── Change sides icon (replaces score for 1 second) ───────────────────
    private function _drawChangeSidesIcon(dc as Graphics.Dc, cx as Number, cy as Number) as Void {
        dc.setColor(AppColors.COLOR_AMBER, AppColors.COLOR_BG);
        dc.drawText(cx, cy + AppLayout.MATCH_CHANGE_SIDE_CY, Graphics.FONT_SMALL,
            _strChangeSide, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawBitmap(cx - _changeSideIcon.getWidth() / 2, cy - _changeSideIcon.getHeight() / 2, _changeSideIcon);
    }

    // ── Serve indicator: glowing arc on serving side ───────────────────────
    private function _drawServeArc(dc as Graphics.Dc, w as Number, h as Number, cx as Number, cy as Number) as Void {
        dc.setPenWidth(4);
        dc.setColor(AppColors.COLOR_SERVE_IND, AppColors.COLOR_BG);
        var arcR = cx - AppLayout.MATCH_ARC_INSET;
        if (_ctrl.serveTeam == 1) {
            dc.drawArc(cx, cy, arcR, Graphics.ARC_COUNTER_CLOCKWISE, 155, 205);
        } else {
            dc.drawArc(cx, cy, arcR, Graphics.ARC_CLOCKWISE, 25, 335);
        }
        dc.setPenWidth(1);
    }

    // ── Heart rate ────────────────────────────────────────────────
    private function _drawHeartRate(dc as Graphics.Dc, cx as Number, h as Number) as Void {
        var hrStr = (_ctrl.sensors.heartRate > 0) ? _ctrl.sensors.heartRate.toString() + " bpm" : "-- bpm";
        dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
        dc.drawText(cx + AppLayout.MATCH_HR_TEXT_X, h - AppLayout.MATCH_HR_Y_FROM_BOT,
            Graphics.FONT_TINY, hrStr, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawBitmap(cx + AppLayout.MATCH_HR_ICON_X, h - AppLayout.MATCH_HR_ICON_Y_FROM_BOT, _heartIcon);
    }

    private function _drawSetEndBanner(dc as Graphics.Dc, w as Number,
                                        h as Number, cx as Number) as Void {
        _drawSetLabel(dc, cx);
        _drawSetPips(dc, cx, w);
        _drawScore(dc, cx, (h * 30) / 100, w, h);

        var winnerIdx = (_ctrl.setJustEndedWinner == 1) ? 0 : 1;
        var winnerStr = _ctrl.setEndDecidesMatch() ? _strWinsMatch[winnerIdx] : _strWinsSet[winnerIdx];
        dc.setColor(AppColors.COLOR_AMBER, AppColors.COLOR_BG);
        dc.drawText(cx, h - AppLayout.MATCH_BANNER_Y_FROM_BOT, Graphics.FONT_TINY, winnerStr, Graphics.TEXT_JUSTIFY_CENTER);

        // Button hint in the (unused) clock row, where the round screen is wide:
        // START confirms, BACK undoes the winning point
        dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
        dc.drawText(cx, AppLayout.MATCH_TIME_Y, Graphics.FONT_XTINY, _strSetEndHint, Graphics.TEXT_JUSTIFY_CENTER);
    }

}
