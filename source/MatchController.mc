// MatchController.mc
// Central game state, sensor management, and FIT recording
import Toybox.Lang;
import Toybox.Sensor;
import Toybox.Position;
import Toybox.ActivityRecording;
import Toybox.FitContributor;
import Toybox.Timer;
import Toybox.Math;
import Toybox.System;
import Toybox.UserProfile;

// ── Match configuration ────────────────────────────────────────────────────
class MatchConfig {
    var maxSets       as Number = 3;    // 1, 3 or 5
    var pointsToWin   as Number = 21;   // Usually 21 (last set 15)
    var mustWinByTwo  as Boolean = true;
    var changeSideEvery as Number = 7;  // Change every N points within a set
    var changeSideEachSet as Boolean = true;
    var lastSetPoints  as Number = 15;  // Points for the deciding set
    var firstServeTeam  as Number  = 1;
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
    var currentSet     as Number  = 1;
    var setsWonA       as Number  = 0;
    var setsWonB       as Number  = 0;
    var pointsA        as Number  = 0;
    var pointsB        as Number  = 0;
    var serveTeam      as Number  = 1;  // 1=Team A, 2=Team B
    var sidesSwapped   as Boolean = false;
    var setHistory     as Array   = [];  // Array of SetStats
    var currentSetStats as SetStats;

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

    // ── FIT recording ──────────────────────────────────────────────────────
    private var _session as ActivityRecording.Session?;
    private var _fitField_score   as FitContributor.Field?;
    private var _fitField_sets    as FitContributor.Field?;

    // ── Pending notifications ──────────────────────────────────────────────
    var pendingSideChange as Boolean = false;
    var matchWinner       as Number  = 0; // 0=none,1=A,2=B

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
        Position.enableLocationEvents(
            Position.LOCATION_CONTINUOUS,
            method(:onPosition)
        );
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
        if (info has :calories && info.calories != null) {
            calories = info.calories;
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
            distanceM += d;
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

        matchStartTimeMs  = System.getTimer();
        currentSetStartMs = matchStartTimeMs;
        currentSetStats   = new SetStats();
        currentSetStats.startTime = matchStartTimeMs;

        // Start FIT recording session
        _startFitSession();

        // Timer to refresh UI every second
        _updateTimer.start(method(:onTimerTick), 1000, true);
    }

    function onTimerTick() as Void {
        WatchUi.requestUpdate();
    }

    function endMatch(winner as Number) as Void {
        matchFinished = true;
        matchWinner   = winner;
        _updateTimer.stop();
        _stopFitSession();
    }

    // ══════════════════════════════════════════════════════════════════════
    // SCORING
    // ══════════════════════════════════════════════════════════════════════

    function addPointA() as Void {
        if (!matchStarted || matchFinished) { return; }
        pointsA++;
        serveTeam = 1;
        _checkSetEnd();
        _checkSideChange();
        WatchUi.requestUpdate();
    }

    function addPointB() as Void {
        if (!matchStarted || matchFinished) { return; }
        pointsB++;
        serveTeam = 2;
        _checkSetEnd();
        _checkSideChange();
        WatchUi.requestUpdate();
    }

    function undoLastPoint() as Void {
        if (!matchStarted || matchFinished) { return; }
        if (serveTeam == 1 && pointsA > 0) {
            pointsA--;
        } else if (serveTeam == 2 && pointsB > 0) {
            pointsB--;
        }
        WatchUi.requestUpdate();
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
        if (setsWonA >= setsNeeded) {
            endMatch(1);
        } else if (setsWonB >= setsNeeded) {
            endMatch(2);
        } else {
            _startNewSet();
        }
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
        pendingSideChange = config.changeSideEachSet;
        sidesSwapped = !sidesSwapped;
        currentSetStats = new SetStats();
        currentSetStats.startTime = System.getTimer();
        currentSetStartMs = currentSetStats.startTime;
    }

    // ── Side change check ──────────────────────────────────────────────────
    private function _checkSideChange() as Void {
        if (config.changeSideEvery <= 0) { return; }
        var total = pointsA + pointsB;
        // In the last set, also change at half of target
        var halfTarget = pointsNeededThisSet() / 2;
        var shouldChange = false;
        if (currentSet == config.maxSets && total == halfTarget) {
            shouldChange = true;
        } else if (total % config.changeSideEvery == 0 && total > 0) {
            shouldChange = true;
        }
        if (shouldChange) {
            sidesSwapped = !sidesSwapped;
            pendingSideChange = true;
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
        var opts = {
            :name    => "Beach Volleyball",
            :sport   => Activity.SPORT_GENERIC,
            :subSport => Activity.SUB_SPORT_GENERIC
        };
        _session = ActivityRecording.createSession(opts);
        if (_session != null) {
            // Custom fields for score tracking
            _fitField_score = _session.createField(
                "score", 0,
                FitContributor.DATA_TYPE_STRING,
                { :nativeNum => 0, :mesgType => FitContributor.MESG_TYPE_SESSION }
            );
            _fitField_sets = _session.createField(
                "sets", 1,
                FitContributor.DATA_TYPE_STRING,
                { :nativeNum => 0, :mesgType => FitContributor.MESG_TYPE_SESSION }
            );
            _session.start();
        }
    }

    private function _stopFitSession() as Void {
        if (_session != null) {
            // Write final score
            if (_fitField_score != null) {
                _fitField_score.setData(pointsA.toString() + "-" + pointsB.toString());
            }
            if (_fitField_sets != null) {
                _fitField_sets.setData(setsWonA.toString() + "-" + setsWonB.toString());
            }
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
