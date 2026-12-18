// MatchController.mc
// Core match logic: scoring, lifecycle, side changes, undo.
// Data classes live in MatchModel.mc.
// Sensor management lives in SensorManager.mc.
// FIT recording lives in FitRecorder.mc.
import Toybox.Lang;
import Toybox.Timer;
import Toybox.System;
import Toybox.Attention;
import Toybox.WatchUi;

// ── Main controller ────────────────────────────────────────────────────────
class MatchController {

    // ── Match settings ─────────────────────────────────────────────────────
    var config as MatchConfig;

    // ── Sub-managers (public so views can read sensor data) ────────────────
    var sensors as SensorManager;
    private var _fit as FitRecorder;

    // ── Match state ────────────────────────────────────────────────────────
    var matchStarted   as Boolean = false;
    var matchFinished  as Boolean = false;
    var setJustEnded as Boolean = false;
    var setJustEndedWinner as Number = 0;
    var currentSet     as Number  = 1;
    var setsWonA       as Number  = 0;
    var setsWonB       as Number  = 0;
    var pointsA        as Number  = 0;
    var pointsB        as Number  = 0;
    var serveTeam      as Number  = 1;  // 1=Team A, 2=Team B
    var currentServerA as Number = 1;
    var currentServerB as Number = 1;
    var teamAHasServed as Boolean = false;
    var teamBHasServed as Boolean = false;
    var sidesSwapped   as Boolean = false;
    var touchDisabled  as Boolean = true;
    var teamColorA     as Number  = -1;
    var teamColorB     as Number  = -1;
    var setHistory     as Array   = [];  // Array of SetStats
    var currentSetStats as SetStats;
    private var _history as Array = []; // undo stack

    // ── Timers and notifications ────────────────────────────────────────────
    var matchStartTimeMs  as Number = 0;
    var matchEndTimeMs    as Number = 0; // 0 while the match is running
    var currentSetStartMs as Number = 0;
    var pendingSideChange as Boolean = false;
    var matchWinner       as Number  = 0; // 0=none,1=A,2=B
    var tickCount         as Number  = 0;
    var vibrationEnabled  as Boolean = true;

    private var _updateTimer as Timer.Timer;

    function initialize() {
        config          = new MatchConfig();
        currentSetStats = new SetStats();
        sensors         = new SensorManager(self);
        _fit            = new FitRecorder(self);
        _updateTimer    = new Timer.Timer();
    }

    // ══════════════════════════════════════════════════════════════════════
    // MATCH LIFECYCLE
    // ══════════════════════════════════════════════════════════════════════

    function startMatch() as Void {
        matchStarted   = true;
        matchFinished  = false;
        setJustEnded       = false;
        setJustEndedWinner = 0;
        pendingSideChange  = false;
        tickCount          = 0;
        matchEndTimeMs     = 0;
        setsWonA       = 0;
        setsWonB       = 0;
        currentSet     = 1;
        pointsA        = 0;
        pointsB        = 0;
        sidesSwapped   = false;
        setHistory     = [];
        _history       = []; 
        matchWinner    = 0;
        teamAHasServed = false;
        teamBHasServed = false;
        currentServerA = config.firstServerA;
        currentServerB = config.firstServerB;

        // Mark the starting team as having served so rotation works correctly
        teamAHasServed = (config.firstServeTeam == 1);
        teamBHasServed = (config.firstServeTeam == 2);

        vibrationEnabled = config.vibrationEnabled;
        touchDisabled    = config.touchDisabled;
        teamColorA       = config.teamColorA;
        teamColorB       = config.teamColorB;
        serveTeam        = config.firstServeTeam;

        matchStartTimeMs  = System.getTimer();
        currentSetStartMs = matchStartTimeMs;
        currentSetStats   = new SetStats();
        currentSetStats.startTime = matchStartTimeMs;

        // Start sensors and FIT recording
        sensors.gpsEnabled = config.gpsEnabled;
        sensors.reset();
        sensors.start();
        _fit.startSession();

        _updateTimer.start(method(:onTimerTick), 1000, true);
    }

    function onTimerTick() as Void {
        tickCount++;
        // Icon shows for 2 seconds (tickCount resets to 0 on new set)
        if (pendingSideChange && tickCount >= 2) {
            pendingSideChange = false;
        }
        _fit.updateGraphFields();
        WatchUi.requestUpdate();
    }

    // The match is over, but the activity is only paused, not saved yet:
    // the summary screen lets the user undo the winning point (reopenMatch)
    // or confirm the result (saveSession).
    function endMatch(winner as Number) as Void {
        matchFinished  = true;
        matchWinner    = winner;
        matchEndTimeMs = System.getTimer();
        _updateTimer.stop();
        _fit.pause();
        WatchUi.requestUpdate();
    }

    // Undo a confirmed match end: back to the "set won" banner with the
    // winning point still on the board, so one more BACK removes the point.
    function reopenMatch() as Void {
        if (!matchFinished || !_fit.isOpen() || setHistory.size() == 0) { return; }

        var last = setHistory[setHistory.size() - 1] as SetStats;
        setHistory = setHistory.slice(0, setHistory.size() - 1);
        if (last.winner == 1) { setsWonA--; } else { setsWonB--; }

        currentSetStats    = last;
        currentSetStartMs  = last.startTime;
        matchFinished      = false;
        matchWinner        = 0;
        matchEndTimeMs     = 0;
        setJustEnded       = true;
        setJustEndedWinner = last.winner;

        _fit.resume();
        _updateTimer.start(method(:onTimerTick), 1000, true);
        WatchUi.requestUpdate();
    }

    // Writes the FIT summary and saves the activity. Safe to call more than once.
    function saveSession() as Void {
        stopSensors();
        _fit.save();
    }

    function discardSession() as Void {
        stopSensors();
        _fit.discard();
        matchStarted  = false;
        matchFinished = false;
        setJustEnded  = false;
    }

    function stopSensors() as Void {
        sensors.stop();
        _updateTimer.stop();
    }

    // ══════════════════════════════════════════════════════════════════════
    // SCORING
    // ══════════════════════════════════════════════════════════════════════

    function addPointA() as Void {
        if (!matchStarted || matchFinished) { return; }
        _pushHistory();
        pointsA++;
        _vibratePoint();
        if (serveTeam != 1) {
            if (teamAHasServed) {
                currentServerA = (currentServerA == 1) ? 2 : 1;
            }
        }
        teamAHasServed = true;
        serveTeam = 1;
        _checkSetEnd();
        _checkSideChange();
        WatchUi.requestUpdate();
    }

    function addPointB() as Void {
        if (!matchStarted || matchFinished) { return; }
        _pushHistory();
        pointsB++;
        _vibratePoint();
        if (serveTeam != 2) {
            if (teamBHasServed) {
                currentServerB = (currentServerB == 1) ? 2 : 1;
            }
        }
        teamBHasServed = true;
        serveTeam = 2;
        _checkSetEnd();
        _checkSideChange();
        WatchUi.requestUpdate();
    }

    function canUndo() as Boolean {
        return matchStarted && !matchFinished && _history.size() > 0;
    }

    // True when no point has been played yet in this match
    function isMatchUntouched() as Boolean {
        return matchStarted && !matchFinished && currentSet == 1
            && pointsA == 0 && pointsB == 0 && setHistory.size() == 0;
    }

    function undoLastPoint() as Void {
        if (!canUndo()) { return; }

        var prev = _history[_history.size() - 1] as Dictionary;
        _history = _history.slice(0, _history.size() - 1);

        pointsA        = prev[:pointsA];
        pointsB        = prev[:pointsB];
        serveTeam      = prev[:serveTeam];
        currentServerA = prev[:currentServerA];
        currentServerB = prev[:currentServerB];
        teamAHasServed  = prev[:teamAHasServed];
        teamBHasServed  = prev[:teamBHasServed];

        WatchUi.requestUpdate();
    }

    private function _pushHistory() as Void {
        _history.add({
            :pointsA        => pointsA,
            :pointsB        => pointsB,
            :serveTeam      => serveTeam,
            :currentServerA => currentServerA,
            :currentServerB => currentServerB,
            :teamAHasServed => teamAHasServed,
            :teamBHasServed => teamBHasServed
        });
        if (_history.size() > 10) {
            _history = _history.slice(1, null);
        }
    }

    // ── Set logic ──────────────────────────────────────────────────────────

    function pointsNeededThisSet() as Number {
        if (currentSet == config.maxSets) {
            return config.lastSetPoints;
        }
        return config.pointsToWin;
    }

    private function _checkSetEnd() as Void {
        var pts  = pointsNeededThisSet();
        var aWon = _teamWonSet(pointsA, pointsB, pts);
        var bWon = _teamWonSet(pointsB, pointsA, pts);
        if (!aWon && !bWon) { return; }

        setJustEnded       = true;
        _vibrateFullOneSecond();
        setJustEndedWinner = aWon ? 1 : 2;
        matchWinner        = 0; // recalculated in confirmSetEnd
    }

    // Sets a team needs to win the match
    function setsNeededToWin() as Number {
        return (config.maxSets / 2) + 1;
    }

    // True while the set-end banner is shown for the set that decides the match
    function setEndDecidesMatch() as Boolean {
        if (!setJustEnded) { return false; }
        var won = (setJustEndedWinner == 1) ? setsWonA : setsWonB;
        return won + 1 >= setsNeededToWin();
    }

    // BACK on the set-end banner: the winning point was a mistake
    function cancelSetEnd() as Void {
        if (!setJustEnded) { return; }
        setJustEnded       = false;
        setJustEndedWinner = 0;
        undoLastPoint();
    }

    function confirmSetEnd() as Void {
        if (!setJustEnded) { return; }
        var endsMatch = setEndDecidesMatch();
        setJustEnded = false;

        _recordSetEnd(setJustEndedWinner, endsMatch);
        if (setJustEndedWinner == 1) { setsWonA++; } else { setsWonB++; }

        _vibrateFullOneSecond();
        if (endsMatch) {
            endMatch(setJustEndedWinner);
        } else {
            _startNewSet();
        }
        WatchUi.requestUpdate();
    }

    private function _teamWonSet(myPts as Number, oppPts as Number, target as Number) as Boolean {
        if (!config.mustWinByTwo) { return myPts >= target; }
        return myPts >= target && (myPts - oppPts) >= 2;
    }

    private function _recordSetEnd(winner as Number, isLastSet as Boolean) as Void {
        var now = System.getTimer();
        currentSetStats.pointsTeamA = pointsA;
        currentSetStats.pointsTeamB = pointsB;
        currentSetStats.durationMs  = now - currentSetStats.startTime;
        currentSetStats.winner      = winner;
        setHistory.add(currentSetStats);
        _fit.recordSetEnd(isLastSet);
    }

    private function _startNewSet() as Void {
        currentSet++;
        pointsA           = 0;
        pointsB           = 0;
        sidesSwapped      = !sidesSwapped;
        tickCount         = 0;
        pendingSideChange = false;

        currentSetStats           = new SetStats();
        currentSetStats.startTime = System.getTimer();
        currentSetStartMs         = currentSetStats.startTime;

        teamAHasServed = false;
        teamBHasServed = false;
        currentServerA = config.firstServerA;
        currentServerB = config.firstServerB;
        teamAHasServed = (config.firstServeTeam == 1);
        teamBHasServed = (config.firstServeTeam == 2);
        serveTeam      = config.firstServeTeam;        
        _history = [];
        
        if (config.changeSideEachSet) {
            _vibrateFullOneSecond();
            pendingSideChange = true;
        }
    }

    // ── Side change ────────────────────────────────────────────────────────

    private function _checkSideChange() as Void {
        var interval = (currentSet == config.maxSets)
            ? config.changeSideEveryTiebreak
            : config.changeSideEvery;
        if (interval <= 0) { return; }

        var total = pointsA + pointsB;
        if (total % interval == 0 && total > 0) {
            sidesSwapped      = !sidesSwapped;
            pendingSideChange = true;
            _vibrateFullOneSecond();
        }
    }

    function acknowledgedSideChange() as Void {
        pendingSideChange = false;
    }

    // ── Serve adjustment ───────────────────────────────────────────────────

    function adjustServe(team as Number, playerA as Number, playerB as Number) as Void {
        if (pointsA == 0 && pointsB == 0) {
            serveTeam      = team;
            currentServerA = playerA;
            currentServerB = playerB;
            config.firstServeTeam = team;
            config.firstServerA   = playerA;
            config.firstServerB   = playerB;
            teamAHasServed = (team == 1);
            teamBHasServed = (team == 2);
        } else {
            serveTeam      = team;
            teamAHasServed = true;
            teamBHasServed = true;
            if (team == 1) {
                currentServerA = playerA;
                currentServerB = (playerB == 1) ? 2 : 1;
            } else {
                currentServerB = playerB;
                currentServerA = (playerA == 1) ? 2 : 1;
            }
        }
        WatchUi.requestUpdate();
    }

    // ── Vibration ──────────────────────────────────────────────────────────

    private function _vibratePoint() as Void {
        if (!vibrationEnabled) { return; }
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(75, 100)]);
        }
    }

    private function _vibrateFullOneSecond() as Void {
        if (!vibrationEnabled) { return; }
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(100, 1000)]);
        }
    }

    // ══════════════════════════════════════════════════════════════════════
    // TIMERS
    // ══════════════════════════════════════════════════════════════════════

    // Clock frozen at the moment the match ended
    private function _clockMs() as Number {
        return (matchEndTimeMs != 0) ? matchEndTimeMs : System.getTimer();
    }

    function elapsedMatchMs() as Number {
        if (!matchStarted) { return 0; }
        return _clockMs() - matchStartTimeMs;
    }

    function elapsedSetMs() as Number {
        if (!matchStarted) { return 0; }
        return _clockMs() - currentSetStartMs;
    }

    // ══════════════════════════════════════════════════════════════════════
    // HELPERS
    // ══════════════════════════════════════════════════════════════════════

    // Time of day, following the watch's 12/24-hour setting:
    // "14:05" / "2:05" (withSeconds: "14:05:09" / "2:05:09")
    static function formatClock(withSeconds as Boolean) as String {
        var ct = System.getClockTime();
        var hour = ct.hour;
        var hourStr;
        if (System.getDeviceSettings().is24Hour) {
            hourStr = hour.format("%02d");
        } else {
            hour = hour % 12;
            if (hour == 0) { hour = 12; }
            hourStr = hour.format("%d");
        }
        var s = hourStr + ":" + ct.min.format("%02d");
        if (withSeconds) { s += ":" + ct.sec.format("%02d"); }
        return s;
    }

    // Format milliseconds → "H:MM:SS" or "MM:SS"
    static function formatMs(ms as Number) as String {
        var totalSec = (ms / 1000).toNumber();
        var h = totalSec / 3600;
        var m = (totalSec % 3600) / 60;
        var s = totalSec % 60;
        if (h > 0) {
            return h.format("%d") + ":" + m.format("%02d") + ":" + s.format("%02d");
        }
        return m.format("%d") + ":" + s.format("%02d");
    }
}
