// MatchControllerTest.mc
// Unit tests for scoring, set end, undo and match-end flows.
// (:test) code is only compiled into unit-test builds:
//   monkeyc ... --unit-test   then   monkeydo app.prg <device> /t
import Toybox.Lang;
import Toybox.Test;

(:test)
class TestUtil {
    static function newController(maxSets as Number, points as Number) as MatchController {
        var ctrl = new MatchController();
        var cfg = ctrl.config;
        cfg.maxSets                 = maxSets;
        cfg.pointsToWin             = points;
        cfg.lastSetPoints           = points;
        cfg.mustWinByTwo            = false;
        cfg.changeSideEvery         = 0;
        cfg.changeSideEveryTiebreak = 0;
        cfg.changeSideEachSet       = false;
        cfg.gpsEnabled              = false;
        cfg.vibrationEnabled        = false;
        ctrl.startMatch();
        return ctrl;
    }

    static function score(ctrl as MatchController, team as Number, count as Number) as Void {
        for (var i = 0; i < count; i++) {
            if (team == 1) { ctrl.addPointA(); } else { ctrl.addPointB(); }
        }
    }
}

// Reported bug: match point → BACK (undo) → score the point again → the
// match must end normally.
(:test)
function testUndoMatchPointThenScoreAgainEndsMatch(logger as Logger) as Boolean {
    var ctrl = TestUtil.newController(1, 3);
    TestUtil.score(ctrl, 1, 3);
    Test.assertMessage(ctrl.setJustEnded, "banner after match point");
    Test.assertMessage(ctrl.setEndDecidesMatch(), "banner knows it decides the match");

    ctrl.cancelSetEnd();                                   // BACK on banner
    Test.assertEqualMessage(ctrl.pointsA, 2, "winning point removed");
    Test.assertMessage(!ctrl.setJustEnded, "banner gone");

    ctrl.addPointA();                                      // correct the mistake
    Test.assertMessage(ctrl.setJustEnded, "banner shown again");
    ctrl.confirmSetEnd();                                  // UP / DOWN / START
    Test.assertMessage(ctrl.matchFinished, "match finished");
    Test.assertEqualMessage(ctrl.matchWinner, 1, "team A won");
    Test.assertEqualMessage(ctrl.setsWonA, 1, "one set won");
    Test.assertEqualMessage(ctrl.setHistory.size(), 1, "one set recorded");

    ctrl.discardSession();
    return true;
}

// BACK on the summary screen reopens the match on the banner, a second BACK
// removes the winning point, and the match can still be finished.
(:test)
function testReopenFinishedMatch(logger as Logger) as Boolean {
    var ctrl = TestUtil.newController(3, 2);
    TestUtil.score(ctrl, 1, 2); ctrl.confirmSetEnd();          // set 1: A
    TestUtil.score(ctrl, 2, 2); ctrl.confirmSetEnd();          // set 2: B
    TestUtil.score(ctrl, 1, 2); ctrl.confirmSetEnd();          // set 3: A → match
    Test.assertMessage(ctrl.matchFinished, "match finished");
    Test.assertEqualMessage(ctrl.setHistory.size(), 3, "three sets");
    Test.assertMessage(ctrl.matchEndTimeMs != 0, "match clock frozen");

    ctrl.reopenMatch();                                     // BACK on summary
    Test.assertMessage(!ctrl.matchFinished, "match reopened");
    Test.assertMessage(ctrl.setJustEnded, "back on the banner");
    Test.assertEqualMessage(ctrl.setsWonA, 1, "deciding set un-counted");
    Test.assertEqualMessage(ctrl.setsWonB, 1, "other sets kept");
    Test.assertEqualMessage(ctrl.setHistory.size(), 2, "deciding set removed");
    Test.assertEqualMessage(ctrl.currentSet, 3, "still in set 3");
    Test.assertEqualMessage(ctrl.matchEndTimeMs, 0, "match clock running");

    ctrl.cancelSetEnd();                                    // BACK on banner
    Test.assertEqualMessage(ctrl.pointsA, 1, "winning point removed");
    ctrl.addPointB();                                       // play on
    ctrl.addPointA();
    Test.assertMessage(ctrl.setJustEnded, "set point again");
    ctrl.confirmSetEnd();
    Test.assertMessage(ctrl.matchFinished, "match finished again");
    Test.assertEqualMessage(ctrl.setsWonA, 2, "A won 2 sets");
    Test.assertEqualMessage(ctrl.setHistory.size(), 3, "three sets again");
    var last = ctrl.setHistory[2] as SetStats;
    Test.assertEqualMessage(last.pointsTeamB, 1, "final set score updated");

    ctrl.saveSession();
    ctrl.saveSession(); // second save (e.g. onStop after START) must be a no-op
    return true;
}

// Non-deciding set: confirm starts the next set with a fresh undo history
(:test)
function testSetEndStartsNewSet(logger as Logger) as Boolean {
    var ctrl = TestUtil.newController(3, 2);
    TestUtil.score(ctrl, 2, 2);
    Test.assertMessage(!ctrl.setEndDecidesMatch(), "first set does not decide");
    ctrl.confirmSetEnd();
    Test.assertEqualMessage(ctrl.currentSet, 2, "set 2");
    Test.assertEqualMessage(ctrl.setsWonB, 1, "B won set 1");
    Test.assertMessage(!ctrl.canUndo(), "no undo into the finished set");
    Test.assertMessage(!ctrl.isMatchUntouched(), "match already played");
    ctrl.discardSession();
    return true;
}

// BACK at 0:0 before the first point is the way out of a match
(:test)
function testUntouchedMatch(logger as Logger) as Boolean {
    var ctrl = TestUtil.newController(3, 21);
    Test.assertMessage(ctrl.isMatchUntouched(), "fresh match");
    Test.assertMessage(!ctrl.canUndo(), "nothing to undo");
    ctrl.addPointA();
    Test.assertMessage(!ctrl.isMatchUntouched(), "point played");
    Test.assertMessage(ctrl.canUndo(), "can undo");
    ctrl.undoLastPoint();
    Test.assertMessage(ctrl.isMatchUntouched(), "back to 0:0");
    ctrl.discardSession();
    return true;
}

(:test)
function testTextColorContrast(logger as Logger) as Boolean {
    Test.assertEqualMessage(AppColors.textColorOn(AppColors.TEAM_COLOR_YELLOW), AppColors.COLOR_BG, "yellow → black");
    Test.assertEqualMessage(AppColors.textColorOn(AppColors.TEAM_COLOR_WHITE),  AppColors.COLOR_BG, "white → black");
    Test.assertEqualMessage(AppColors.textColorOn(AppColors.TEAM_COLOR_GREEN),  AppColors.COLOR_BG, "green → black");
    Test.assertEqualMessage(AppColors.textColorOn(AppColors.TEAM_COLOR_RED),    AppColors.COLOR_WHITE, "red → white");
    Test.assertEqualMessage(AppColors.textColorOn(AppColors.TEAM_COLOR_PURPLE), AppColors.COLOR_WHITE, "purple → white");
    return true;
}

// Preset label follows the rules: editing a rule turns it into "Custom",
// putting it back restores the preset name.
(:test)
function testPresetDetection(logger as Logger) as Boolean {
    var cfg = new MatchConfig();
    MatchPresets.applyPreset(PRESET_BEACH, cfg);
    Test.assertEqualMessage(MatchPresets.detectPreset(cfg), PRESET_BEACH, "beach detected");

    cfg.pointsToWin = 15;
    Test.assertEqualMessage(MatchPresets.detectPreset(cfg), PRESET_CUSTOM, "edited rule → custom");
    cfg.pointsToWin = 21;
    Test.assertEqualMessage(MatchPresets.detectPreset(cfg), PRESET_BEACH, "rule restored → beach");

    for (var p = PRESET_CUSTOM + 1; p < MatchPresets.presetCount(); p++) {
        MatchPresets.applyPreset(p, cfg);
        Test.assertEqualMessage(MatchPresets.detectPreset(cfg), p, "every preset is recognised");
    }
    Test.assertEqualMessage(MatchPresets.nextPreset(PRESET_CUSTOM), PRESET_BEACH, "custom → first preset");
    Test.assertEqualMessage(MatchPresets.nextPreset(MatchPresets.presetCount() - 1), PRESET_BEACH, "wraps, skipping custom");
    return true;
}

(:test)
function testClockFormat(logger as Logger) as Boolean {
    var hm  = MatchController.formatClock(false);
    var hms = MatchController.formatClock(true);
    Test.assertMessage(hm.length() >= 4 && hm.length() <= 5, "H:MM or HH:MM: " + hm);
    Test.assertEqualMessage(hms.length(), hm.length() + 3, "seconds appended: " + hms);
    return true;
}
