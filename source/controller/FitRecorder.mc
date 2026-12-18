// FitRecorder.mc
// Manages the Garmin FIT recording session: field creation, lap recording,
// graph data updates, and save/discard.
//
// The developer fields below are only rendered by Garmin Connect when
//   1. resources/fit/fitcontributions.xml describes them (same ids), and
//   2. the app was installed from the Connect IQ Store (a private beta
//      upload is enough). Sideloaded builds record the data into the FIT
//      file, but Garmin Connect has no metadata to display it.
import Toybox.Lang;
import Toybox.Activity;
import Toybox.ActivityRecording;
import Toybox.FitContributor;

// Field ids: must match <fitField id="..."> in resources/fit/fitcontributions.xml
const FIT_ID_GRAPH_A    = 0;
const FIT_ID_GRAPH_B    = 1;
const FIT_ID_LAP_A      = 2;
const FIT_ID_LAP_B      = 3;
const FIT_ID_SESSION_A  = 4;
const FIT_ID_SESSION_B  = 5;
const FIT_ID_GRAPH_LEAD = 6;

class FitRecorder {

    private var _session      as ActivityRecording.Session?;
    private var _fieldGraphA  as FitContributor.Field?;
    private var _fieldGraphB  as FitContributor.Field?;
    private var _fieldGraphLead as FitContributor.Field?;
    private var _fieldLapA    as FitContributor.Field?;
    private var _fieldLapB    as FitContributor.Field?;
    private var _fieldSessA   as FitContributor.Field?;
    private var _fieldSessB   as FitContributor.Field?;

    private var _ctrl as MatchController;

    function initialize(ctrl as MatchController) {
        _ctrl = ctrl;
    }

    function startSession() as Void {
        if (_session != null) { discard(); }

        var session = ActivityRecording.createSession(_sessionOptions());
        _session = session;

        _fieldGraphA = session.createField("team1GraphScore", FIT_ID_GRAPH_A,
            FitContributor.DATA_TYPE_UINT8,
            { :mesgType => FitContributor.MESG_TYPE_RECORD, :units => "pts" });

        _fieldGraphB = session.createField("team2GraphScore", FIT_ID_GRAPH_B,
            FitContributor.DATA_TYPE_UINT8,
            { :mesgType => FitContributor.MESG_TYPE_RECORD, :units => "pts" });

        _fieldLapA = session.createField("team1score", FIT_ID_LAP_A,
            FitContributor.DATA_TYPE_UINT8,
            { :mesgType => FitContributor.MESG_TYPE_LAP, :units => "pts" });

        _fieldLapB = session.createField("team2score", FIT_ID_LAP_B,
            FitContributor.DATA_TYPE_UINT8,
            { :mesgType => FitContributor.MESG_TYPE_LAP, :units => "pts" });

        _fieldSessA = session.createField("team1GameScore", FIT_ID_SESSION_A,
            FitContributor.DATA_TYPE_STRING,
            { :mesgType => FitContributor.MESG_TYPE_SESSION, :count => 40 });

        _fieldSessB = session.createField("team2GameScore", FIT_ID_SESSION_B,
            FitContributor.DATA_TYPE_STRING,
            { :mesgType => FitContributor.MESG_TYPE_SESSION, :count => 40 });

        _fieldGraphLead = session.createField("team1LeadGraphScore", FIT_ID_GRAPH_LEAD,
            FitContributor.DATA_TYPE_SINT16,
            { :mesgType => FitContributor.MESG_TYPE_RECORD, :units => "pts" });

        session.start();
    }

    private function _sessionOptions() as Dictionary {
        var opts = { :name => "Beach Volleyball" } as Dictionary;
        if (Activity has :SPORT_VOLLEYBALL) {
            opts[:sport] = Activity.SPORT_VOLLEYBALL;
            if (Activity has :SUB_SPORT_MATCH) {
                opts[:subSport] = Activity.SUB_SPORT_MATCH;
            }
        } else if (ActivityRecording has :SPORT_VOLLEYBALL) {
            // Older firmware: only the (now deprecated) ActivityRecording enums exist
            opts[:sport] = ActivityRecording.SPORT_VOLLEYBALL;
            if (ActivityRecording has :SUB_SPORT_MATCH) {
                opts[:subSport] = ActivityRecording.SUB_SPORT_MATCH;
            }
        }
        // No :sport → the device records a generic activity
        return opts;
    }

    function isOpen() as Boolean {
        return _session != null;
    }

    // Called every timer tick to feed live score data to graph fields
    function updateGraphFields() as Void {
        if (_fieldGraphA    != null) { _fieldGraphA.setData(_ctrl.pointsA); }
        if (_fieldGraphB    != null) { _fieldGraphB.setData(_ctrl.pointsB); }
        if (_fieldGraphLead != null) { _fieldGraphLead.setData(_ctrl.pointsA - _ctrl.pointsB); }
    }

    // Called at the end of each set. One lap = one set.
    // The last set's lap is not closed here: it stays open so the match end
    // can still be undone, and Session.stop() closes it on save.
    function recordSetEnd(isLastSet as Boolean) as Void {
        if (_session == null) { return; }
        _setLapScore();
        if (!isLastSet) { _session.addLap(); }
    }

    // Match finished: stop the activity timer but keep the session open.
    function pause() as Void {
        if (_session != null && _session.isRecording()) { _session.stop(); }
    }

    // Match end was undone: continue recording.
    function resume() as Void {
        if (_session != null && !_session.isRecording()) { _session.start(); }
    }

    // Writes the session summary ("2 (21, 14, 15)") and saves the activity.
    // Used both for a finished match and for "End Match" / app exit mid-match.
    function save() as Void {
        if (_session == null) { return; }

        _setLapScore(); // the open lap is the current (or final) set
        _writeSessionSummary();

        if (_session.isRecording()) { _session.stop(); }
        _session.save();
        _clear();
    }

    // Called on new-match discard
    function discard() as Void {
        if (_session == null) { return; }
        if (_session.isRecording()) { _session.stop(); }
        _session.discard();
        _clear();
    }

    private function _setLapScore() as Void {
        if (_fieldLapA != null) { _fieldLapA.setData(_ctrl.pointsA); }
        if (_fieldLapB != null) { _fieldLapB.setData(_ctrl.pointsB); }
    }

    private function _writeSessionSummary() as Void {
        var scoresA = "";
        var scoresB = "";
        var history = _ctrl.setHistory;
        for (var i = 0; i < history.size(); i++) {
            var s = history[i] as SetStats;
            if (i > 0) { scoresA += ", "; scoresB += ", "; }
            scoresA += s.pointsTeamA.format("%02d");
            scoresB += s.pointsTeamB.format("%02d");
        }
        // Match ended early (End Match / app exit): include the unfinished set
        if (!_ctrl.matchFinished && (_ctrl.pointsA > 0 || _ctrl.pointsB > 0)) {
            if (history.size() > 0) { scoresA += ", "; scoresB += ", "; }
            scoresA += _ctrl.pointsA.format("%02d");
            scoresB += _ctrl.pointsB.format("%02d");
        }
        if (_fieldSessA != null) { _fieldSessA.setData(_ctrl.setsWonA.toString() + " (" + scoresA + ")"); }
        if (_fieldSessB != null) { _fieldSessB.setData(_ctrl.setsWonB.toString() + " (" + scoresB + ")"); }
    }

    private function _clear() as Void {
        _session        = null;
        _fieldGraphA    = null;
        _fieldGraphB    = null;
        _fieldGraphLead = null;
        _fieldLapA      = null;
        _fieldLapB      = null;
        _fieldSessA     = null;
        _fieldSessB     = null;
    }
}
