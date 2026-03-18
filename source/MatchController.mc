// MatchController.mc
// Central game state, sensor management, and FIT recording
import Toybox.Lang;
import Toybox.Sensor;
import Toybox.Position;
import Toybox.ActivityRecording;
import Toybox.Activity;
import Toybox.FitContributor;
import Toybox.Timer;
import Toybox.Math;
import Toybox.System;
import Toybox.UserProfile;
import Toybox.Attention;

// ── Match configuration ────────────────────────────────────────────────────
class MatchConfig {
    var firstServeTeam  as Number  = 1;
    var firstServerA as Number = 1; // who starts serving for team A
    var firstServerB as Number = 1; // who starts serving for team B
    var maxSets       as Number = 3;    // 1, 3 or 5
    var pointsToWin   as Number = 21;   // Usually 21 (last set 15)
    var mustWinByTwo  as Boolean = true;
    var changeSideEvery as Number = 7;  // Change every N points within a set
    var changeSideEveryTiebreak as Number = 5; // for tiebreak
    var changeSideEachSet as Boolean = true;
    var lastSetPoints  as Number = 15;  // Points for the deciding set
    var gpsEnabled       as Boolean = true;
    var vibrationEnabled as Boolean = true;
    var touchDisabled as Boolean = true;
}

// ── Per-set statistics ─────────────────────────────────────────────────────
class SetStats {
    var pointsTeamA as Number = 0;
    var pointsTeamB as Number = 0;
    var durationMs  as Number = 0;
    var winner      as Number = 0; // 0=none, 1=A, 2=B
    var startTime   as Number = 0;
}

// ── Main controller ────────────────────────────────────────────────────────
class MatchController {

    // ── Match settings ─────────────────────────────────────────────────────
    var config as MatchConfig;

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
    var currentServerA as Number = 1; // current server for team A
    var currentServerB as Number = 1; // current server for team B
    var teamAHasServed as Boolean = false;
    var teamBHasServed as Boolean = false;
    var sidesSwapped   as Boolean = false;
    var touchDisabled as Boolean = true;
    var setHistory     as Array   = [];  // Array of SetStats    
    var currentSetStats as SetStats;
    private var _history as Array = []; // for the correct undo functionality

    // ── Match timer ────────────────────────────────────────────────────────
    var matchStartTimeMs  as Number = 0;
    var currentSetStartMs as Number = 0;
    var _updateTimer      as Timer.Timer;

    // ── Sensor data ────────────────────────────────────────────────────────
    var heartRate      as Number  = 0;
    var calories       as Number  = 0;
    var distanceM      as Float   = 0.0f;
    var lastPosition   as Position.Location?;
    var positionAccumM as Float   = 0.0f;
    var gpsEnabled       as Boolean = true;
    var vibrationEnabled as Boolean = true;

    // ── FIT recording ──────────────────────────────────────────────────────
    private var _session as ActivityRecording.Session?;
    private var _fitField_score   as FitContributor.Field?;
    private var _fitField_sets    as FitContributor.Field?;

    // ── Pending notifications ──────────────────────────────────────────────
    var pendingSideChange as Boolean = false;
    var matchWinner       as Number  = 0; // 0=none,1=A,2=B
    var tickCount         as Number = 0;

    function initialize() {
        config = new MatchConfig();
        currentSetStats = new SetStats();
        _updateTimer = new Timer.Timer();
    }

    // ══════════════════════════════════════════════════════════════════════
    // SENSOR MANAGEMENT
    // ══════════════════════════════════════════════════════════════════════

    function initSensors() as Void {
        // Heart rate + calories via Sensor API
        Sensor.setEnabledSensors([Sensor.SENSOR_HEARTRATE]);
        Sensor.enableSensorEvents(method(:onSensorData));

        // GPS positioning
        if (gpsEnabled) {
            Position.enableLocationEvents(
                Position.LOCATION_CONTINUOUS,
                method(:onPosition)
            );
        }
    }

    function stopSensors() as Void {
        Sensor.enableSensorEvents(null);
        Position.enableLocationEvents(Position.LOCATION_DISABLE, null);
        _updateTimer.stop();
    }

    // Sensor callback – heart rate & calories
    function onSensorData(info as Sensor.Info) as Void {
        if (info has :heartRate && info.heartRate != null) {
            heartRate = info.heartRate;
        }
        // Calories come from Activity, not Sensor
        var actInfo = Activity.getActivityInfo();
        if (actInfo != null && actInfo.calories != null) {
            calories = actInfo.calories;
        }
    }

    // GPS callback – accumulate distance
    function onPosition(info as Position.Info) as Void {
        if (info.accuracy < Position.QUALITY_USABLE) { return; }
        if (!matchStarted || matchFinished) {
            lastPosition = info.position;
            return;
        }
        if (lastPosition != null) {
            var d = calcDistanceM(lastPosition, info.position);
            // Only count movement above 2 metres to filter GPS drift
            if (d > 2.0f) {
                distanceM += d;
                lastPosition = info.position;
            }
        }
        lastPosition = info.position;
    }

    // Simple Haversine distance (metres)
    private function calcDistanceM(a as Position.Location, b as Position.Location) as Float {
        var la = a.toRadians();
        var lb = b.toRadians();
        var dLat = lb[0] - la[0];
        var dLon = lb[1] - la[1];
        var sinLat = Math.sin(dLat / 2.0);
        var sinLon = Math.sin(dLon / 2.0);
        var h = sinLat * sinLat + Math.cos(la[0]) * Math.cos(lb[0]) * sinLon * sinLon;
        return (2.0 * 6371000.0 * Math.asin(Math.sqrt(h))).toFloat();
    }

    // ══════════════════════════════════════════════════════════════════════
    // MATCH LIFECYCLE
    // ══════════════════════════════════════════════════════════════════════

    function startMatch() as Void {
        matchStarted   = true;
        matchFinished  = false;
        setsWonA       = 0;
        setsWonB       = 0;
        currentSet     = 1;
        pointsA        = 0;
        pointsB        = 0;
        sidesSwapped   = false;
        setHistory     = [];
        distanceM      = 0.0f;
        matchWinner    = 0;
        teamAHasServed = false;
        teamBHasServed = false;
        currentServerA = config.firstServerA;
        currentServerB = config.firstServerB;
        gpsEnabled       = config.gpsEnabled;
        vibrationEnabled = config.vibrationEnabled;

        // mark the starting team as already having served ──
        // so when they get serve back they correctly rotate to next player
        teamAHasServed = (config.firstServeTeam == 1);
        teamBHasServed = (config.firstServeTeam == 2);

        serveTeam = config.firstServeTeam;

        matchStartTimeMs  = System.getTimer();
        currentSetStartMs = matchStartTimeMs;
        currentSetStats   = new SetStats();
        currentSetStats.startTime = matchStartTimeMs;

        // Start FIT recording session
        _startFitSession();
         touchDisabled = config.touchDisabled;

        // Timer to refresh UI every second
        _updateTimer.start(method(:onTimerTick), 1000, true);
    }

    function onTimerTick() as Void {
        tickCount++;
        // Auto-clear side change notification after few seconds
        if (pendingSideChange && tickCount % 2 == 0) {
            pendingSideChange = false;
        }
        WatchUi.requestUpdate();
    }

    function endMatch(winner as Number) as Void {
        matchFinished = true;
        matchWinner   = winner;
        _updateTimer.stop();        
        _stopFitSession();
         // Push summary view
        var summaryView = new SummaryView(self);
        var summaryDelegate = new SummaryDelegate(summaryView, self);
        WatchUi.pushView(summaryView, summaryDelegate, WatchUi.SLIDE_UP);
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
            // Team A is getting serve back
            if (teamAHasServed) {
                // They've served before in this set — rotate player
                currentServerA = (currentServerA == 1) ? 2 : 1;
            }
            // First time they get serve — keep config.firstServerA as is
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
            // Team B is getting serve back
            if (teamBHasServed) {
                // They've served before in this set — rotate player
                currentServerB = (currentServerB == 1) ? 2 : 1;
            }
            // First time they get serve — keep config.firstServerB as is
        }
        teamBHasServed = true;
        serveTeam = 2;
        _checkSetEnd();
        _checkSideChange();
        WatchUi.requestUpdate();
    }

    function undoLastPoint() as Void {
        if (!matchStarted || matchFinished) { return; }
        if (_history.size() == 0) { return; }

        // Pop last state
        var prev = _history[_history.size() - 1];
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

    // Call this at the START of addPointA and addPointB
    private function _pushHistory() as Void {
        _history.add({
            :pointsA       => pointsA,
            :pointsB       => pointsB,
            :serveTeam     => serveTeam,
            :currentServerA => currentServerA,
            :currentServerB => currentServerB,
            :teamAHasServed => teamAHasServed,
            :teamBHasServed => teamBHasServed
        });
        // Keep only last 10 states to save memory
        if (_history.size() > 10) {
            _history = _history.slice(1, null);
        }
    }

    // ── Determine points needed to win this set ────────────────────────────
    function pointsNeededThisSet() as Number {
        var setsNeeded = (config.maxSets / 2) + 1;
        // Last possible set uses config.lastSetPoints
        if (currentSet == config.maxSets) {
            return config.lastSetPoints;
        }
        return config.pointsToWin;
    }

    // ── Check if current set is over ───────────────────────────────────────
    private function _checkSetEnd() as Void {
        var pts = pointsNeededThisSet();
        var aWon = _teamWonSet(pointsA, pointsB, pts);
        var bWon = _teamWonSet(pointsB, pointsA, pts);

        if (!aWon && !bWon) { return; }

        var winner = aWon ? 1 : 2;
        _recordSetEnd(winner);

        if (winner == 1) { setsWonA++; } else { setsWonB++; }

        var setsNeeded = (config.maxSets / 2) + 1;
        if (setsWonA >= setsNeeded || setsWonB >= setsNeeded) {
            setJustEnded = true;
            setJustEndedWinner = winner;
            matchWinner = setsWonA >= setsNeeded ? 1 : 2;
        } else {
            setJustEnded = true;
            setJustEndedWinner = winner;
            matchWinner = 0;
        }
    }

    function confirmSetEnd() as Void {
        if (!setJustEnded) { return; }
        setJustEnded = false;

        var setsNeeded = (config.maxSets / 2) + 1;
        if (setsWonA >= setsNeeded || setsWonB >= setsNeeded) {
            endMatch(matchWinner);
        } else {
            _startNewSet();
        }
        WatchUi.requestUpdate();
    }

    private function _teamWonSet(myPts as Number, oppPts as Number, target as Number) as Boolean {
        if (!config.mustWinByTwo) {
            return myPts >= target;
        }
        return myPts >= target && (myPts - oppPts) >= 2;
    }

    private function _recordSetEnd(winner as Number) as Void {
        var now = System.getTimer();
        currentSetStats.pointsTeamA = pointsA;
        currentSetStats.pointsTeamB = pointsB;
        currentSetStats.durationMs  = now - currentSetStats.startTime;
        currentSetStats.winner      = winner;
        setHistory.add(currentSetStats);
    }

    private function _startNewSet() as Void {
        currentSet++;
        pointsA = 0;
        pointsB = 0;
        
        sidesSwapped = !sidesSwapped;
        tickCount = 0; // ← reset so side change text starts fresh
        currentSetStats = new SetStats();
        currentSetStats.startTime = System.getTimer();
        currentSetStartMs = currentSetStats.startTime;

        teamAHasServed = false;
        teamBHasServed = false;
        currentServerA = config.firstServerA;
        currentServerB = config.firstServerB;
        teamAHasServed = (config.firstServeTeam == 1);
        teamBHasServed = (config.firstServeTeam == 2);

        serveTeam = config.firstServeTeam;

        if (config.changeSideEachSet) {
            _vibrateSideChange();
            // Show the text briefly using tickCount reset
            // tickCount = 0 means first 6 ticks will show "CHANGE SIDES"
            pendingSideChange = true;
        }
    }

    // ── Side change check ──────────────────────────────────────────────────
    private function _checkSideChange() as Void {
        var interval = (currentSet == config.maxSets)
            ? config.changeSideEveryTiebreak
            : config.changeSideEvery;

        if (interval <= 0) { return; }

        var total = pointsA + pointsB;

        if (total % interval == 0 && total > 0) {
            sidesSwapped = !sidesSwapped;
            pendingSideChange = true;
           _vibrateSideChange();
        }
    }

    function adjustServe(team as Number, playerA as Number, playerB as Number) as Void {
        if (pointsA == 0 && pointsB == 0) {
            // Full reset at 0:0
            serveTeam      = team;
            currentServerA = playerA;
            currentServerB = playerB;
            config.firstServeTeam = team;
            config.firstServerA   = playerA;
            config.firstServerB   = playerB;
            teamAHasServed = (team == 1);
            teamBHasServed = (team == 2);
        } else {
            // Mid-match adjustment
            serveTeam = team;
            teamAHasServed = true;
            teamBHasServed = true;

            if (team == 1) {
                // Team A is serving now
                // Set A's current server to exactly what was chosen
                currentServerA = playerA;
                // Team B is NOT serving — store opposite of chosen
                // so when they get serve back, rotation gives correct player
                currentServerB = (playerB == 1) ? 2 : 1;
            } else {
                // Team B is serving now
                // Set B's current server to exactly what was chosen
                currentServerB = playerB;
                // Team A is NOT serving — store opposite of chosen
                currentServerA = (playerA == 1) ? 2 : 1;
            }
        }
        WatchUi.requestUpdate();
    }

    private function _vibratePoint() as Void {
        if (!vibrationEnabled) { return; }
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(50, 100)]);
        }
    }

    private function _vibrateSideChange() as Void {
        if (!vibrationEnabled) { return; }
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(100, 1000)]);
        }
    }

    function acknowledgedSideChange() as Void {
        pendingSideChange = false;
    }

    // ══════════════════════════════════════════════════════════════════════
    // TIMERS
    // ══════════════════════════════════════════════════════════════════════

    function elapsedMatchMs() as Number {
        if (!matchStarted) { return 0; }
        return System.getTimer() - matchStartTimeMs;
    }

    function elapsedSetMs() as Number {
        if (!matchStarted) { return 0; }
        return System.getTimer() - currentSetStartMs;
    }

    // ══════════════════════════════════════════════════════════════════════
    // FIT SESSION (Garmin Connect integration)
    // ══════════════════════════════════════════════════════════════════════

    private function _startFitSession() as Void {
        
        var sport    = ActivityRecording.SPORT_GENERIC;
        var subSport = ActivityRecording.SUB_SPORT_GENERIC;

        // Use volleyball sport type if supported, fallback to generic
        if (ActivityRecording has :SPORT_VOLLEYBALL) {
            sport = ActivityRecording.SPORT_VOLLEYBALL;
            subSport = ActivityRecording.SUB_SPORT_EXERCISE;
        }

        var opts = {
            :name    => "Beach Volleyball",
            :sport   => Activity.SPORT_GENERIC,
            :subSport => Activity.SUB_SPORT_GENERIC
        };
        _session = ActivityRecording.createSession(opts);
        if (_session != null) {
            // Custom fields for score tracking
            _fitField_score = _session.createField(
                WatchUi.loadResource(Rez.Strings.ScoreString) as String, 0,
                FitContributor.DATA_TYPE_STRING,
                { :nativeNum => 0, :mesgType => FitContributor.MESG_TYPE_SESSION, :count => 15 }
            );
            _fitField_sets = _session.createField(
                WatchUi.loadResource(Rez.Strings.SetsString) as String, 1,
                FitContributor.DATA_TYPE_STRING,
                { :nativeNum => 0, :mesgType => FitContributor.MESG_TYPE_SESSION, :count => 15 }
            );
            _session.start();
        }
    }

    private function _stopFitSession() as Void {
        if (_session != null) {
            // Build score string
            var scoreStr = "";
            for (var i = 0; i < setHistory.size(); i++) {
                var s = setHistory[i] as SetStats;
                if (i > 0) { scoreStr += ", "; }
                scoreStr += s.pointsTeamA.toString() + "-" + s.pointsTeamB.toString();
            }

            // Set data BEFORE stopping — this is critical!
            if (_fitField_score != null) {
                _fitField_score.setData(scoreStr);
            }
            if (_fitField_sets != null) {
                _fitField_sets.setData(setsWonA.toString() + "-" + setsWonB.toString());
            }

            // Stop AFTER setting data
            _session.stop();
            _session.save();
            _session = null;
        }
    }

    function saveSession() as Void {
        // Called on app exit; ensure session is saved even if match wasn't finished
        if (_session != null) {
            _session.stop();
            _session.save();
            _session = null;
        }
    }

    // ══════════════════════════════════════════════════════════════════════
    // HELPERS
    // ══════════════════════════════════════════════════════════════════════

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
