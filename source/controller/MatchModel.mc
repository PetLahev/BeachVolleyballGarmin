// MatchModel.mc
// Plain data classes: match configuration and per-set statistics.
import Toybox.Lang;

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
    var teamColorA as Number = -1;
    var teamColorB as Number = -1;
}

// ── Per-set statistics ─────────────────────────────────────────────────────
class SetStats {
    var pointsTeamA as Number = 0;
    var pointsTeamB as Number = 0;
    var durationMs  as Number = 0;
    var winner      as Number = 0; // 0=none, 1=A, 2=B
    var startTime   as Number = 0;
}
