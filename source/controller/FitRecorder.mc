// FitRecorder.mc
// Manages the Garmin FIT recording session: field creation, lap recording,
// graph data updates, and save/discard.
import Toybox.Lang;
import Toybox.ActivityRecording;
import Toybox.FitContributor;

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
        var sport    = ActivityRecording.SPORT_GENERIC;
        var subSport = ActivityRecording.SUB_SPORT_GENERIC;

        if (ActivityRecording has :SPORT_VOLLEYBALL) {
            sport = ActivityRecording.SPORT_VOLLEYBALL;
            if (ActivityRecording has :SUB_SPORT_MATCH) {
                subSport = ActivityRecording.SUB_SPORT_MATCH;
            }
        }

        var opts = {
            :name     => "Beach Volleyball",
            :sport    => sport,
            :subSport => subSport
        };
        _session = ActivityRecording.createSession(opts);
        if (_session != null) {
            _fieldGraphA = _session.createField("team1GraphScore", 0,
                FitContributor.DATA_TYPE_UINT8,
                { :nativeNum => 0, :mesgType => FitContributor.MESG_TYPE_RECORD });

            _fieldGraphB = _session.createField("team2GraphScore", 1,
                FitContributor.DATA_TYPE_UINT8,
                { :nativeNum => 0, :mesgType => FitContributor.MESG_TYPE_RECORD });

            _fieldLapA = _session.createField("team1score", 2,
                FitContributor.DATA_TYPE_UINT8,
                { :nativeNum => 0, :mesgType => FitContributor.MESG_TYPE_LAP });

            _fieldLapB = _session.createField("team2score", 3,
                FitContributor.DATA_TYPE_UINT8,
                { :nativeNum => 0, :mesgType => FitContributor.MESG_TYPE_LAP });

            _fieldSessA = _session.createField("team1GameScore", 4,
                FitContributor.DATA_TYPE_STRING,
                { :nativeNum => 0, :mesgType => FitContributor.MESG_TYPE_SESSION, :count => 40 });

            _fieldSessB = _session.createField("team2GameScore", 5,
                FitContributor.DATA_TYPE_STRING,
                { :nativeNum => 0, :mesgType => FitContributor.MESG_TYPE_SESSION, :count => 40 });

            _fieldGraphLead = _session.createField("team1LeadGraphScore", 6,
                FitContributor.DATA_TYPE_SINT16,
                { :nativeNum => 0, :mesgType => FitContributor.MESG_TYPE_RECORD });

            _session.start();
        }
    }

    // Called every timer tick to feed live score data to graph fields
    function updateGraphFields() as Void {
        if (_fieldGraphA    != null) { _fieldGraphA.setData(_ctrl.pointsA); }
        if (_fieldGraphB    != null) { _fieldGraphB.setData(_ctrl.pointsB); }
        if (_fieldGraphLead != null) { _fieldGraphLead.setData(_ctrl.pointsA - _ctrl.pointsB); }
    }

    // Called at the end of each set to write lap data
    function recordSetEnd() as Void {
        if (_session == null) { return; }
        if (_fieldLapA != null) { _fieldLapA.setData(_ctrl.pointsA); }
        if (_fieldLapB != null) { _fieldLapB.setData(_ctrl.pointsB); }
        _session.addLap();
    }

    // Called when match ends naturally – writes session summary then saves
    function stopAndSave() as Void {
        if (_session == null) { return; }

        // Build summary strings: "2 (21, 14, 15)"
        var scoresA = "";
        var scoresB = "";
        var history = _ctrl.setHistory;
        for (var i = 0; i < history.size(); i++) {
            var s = history[i] as SetStats;
            if (i > 0) { scoresA += ", "; scoresB += ", "; }
            scoresA += s.pointsTeamA.format("%02d");
            scoresB += s.pointsTeamB.format("%02d");
        }
        var team1Str = _ctrl.setsWonA.toString() + " (" + scoresA + ")";
        var team2Str = _ctrl.setsWonB.toString() + " (" + scoresB + ")";

        if (_fieldSessA != null) { _fieldSessA.setData(team1Str); }
        if (_fieldSessB != null) { _fieldSessB.setData(team2Str); }

        // Final lap scores from last set in history
        if (history.size() > 0) {
            var last = history[history.size() - 1] as SetStats;
            if (_fieldLapA != null) { _fieldLapA.setData(last.pointsTeamA); }
            if (_fieldLapB != null) { _fieldLapB.setData(last.pointsTeamB); }
        }

        _session.stop();
        _session.save();
        _session = null;
    }

    // Called on manual save (app exit before natural finish)
    function save() as Void {
        if (_session == null) { return; }
        _session.stop();
        _session.save();
        _session = null;
    }

    // Called on new-match discard
    function discard() as Void {
        if (_session == null) { return; }
        _session.discard();
        _session = null;
    }
}
