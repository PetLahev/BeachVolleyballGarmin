// MatchPresets.mc
// Predefined match configurations
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

const PRESET_CUSTOM = 0;
const PRESET_BEACH  = 1;
const PRESET_3_15 = 2;
const PRESET_2_15 = 3;
const PRESET_1_21 = 4;
const PRESET_FREE = 5;

class MatchPresets {

    static function applyPreset(preset as Number, config as MatchConfig) as Void {
        switch (preset) {
            case PRESET_BEACH:
                config.maxSets                 = 3;
                config.pointsToWin             = 21;
                config.lastSetPoints           = 15;
                config.mustWinByTwo            = true;
                config.changeSideEvery         = 7;
                config.changeSideEveryTiebreak = 5;
                config.changeSideEachSet       = false;
                break;
            case PRESET_3_15:
                config.maxSets                 = 5;
                config.pointsToWin             = 15;
                config.lastSetPoints           = 15;
                config.mustWinByTwo            = true;
                config.changeSideEvery         = 0;
                config.changeSideEveryTiebreak = 0;
                config.changeSideEachSet       = true;
                break;
            case PRESET_2_15:
                config.maxSets                 = 3;
                config.pointsToWin             = 15;
                config.lastSetPoints           = 11;
                config.mustWinByTwo            = true;
                config.changeSideEvery         = 0;
                config.changeSideEveryTiebreak = 0;
                config.changeSideEachSet       = true;
                break;
            case PRESET_1_21:
                config.maxSets                 = 1;
                config.pointsToWin             = 21;
                config.lastSetPoints           = 21;
                config.mustWinByTwo            = true;
                config.changeSideEvery         = 0;
                config.changeSideEveryTiebreak = 0;
                config.changeSideEachSet       = false;
                break;
            case PRESET_FREE:
                config.maxSets                 = 1;
                config.pointsToWin             = 99;
                config.lastSetPoints           = 99;
                config.mustWinByTwo            = true;
                config.changeSideEvery         = 0;
                config.changeSideEveryTiebreak = 0;
                config.changeSideEachSet       = false;
                break;
            // PRESET_CUSTOM — do nothing, keep whatever user set
        }
    }

    static function presetName(preset as Number) as String {
        switch (preset) {
            case PRESET_BEACH:  return WatchUi.loadResource(Rez.Strings.PresetBeach) as String;
            case PRESET_3_15:   return WatchUi.loadResource(Rez.Strings.Preset3To15) as String;
            case PRESET_2_15:   return WatchUi.loadResource(Rez.Strings.Preset2To15_11) as String;
            case PRESET_1_21:   return WatchUi.loadResource(Rez.Strings.Preset1To21) as String;
            case PRESET_FREE:   return WatchUi.loadResource(Rez.Strings.PresetFree) as String;
            default:            return WatchUi.loadResource(Rez.Strings.PresetCustom) as String;
        }
    }

    static function presetCount() as Number {
        return 6; // ADJUST when changed!
    }

    // Which preset the current rules correspond to; PRESET_CUSTOM when the
    // user changed a rule so that no preset matches any more.
    static function detectPreset(config as MatchConfig) as Number {
        var probe = new MatchConfig();
        for (var p = PRESET_CUSTOM + 1; p < presetCount(); p++) {
            applyPreset(p, probe);
            if (probe.maxSets                 == config.maxSets &&
                probe.pointsToWin             == config.pointsToWin &&
                probe.lastSetPoints           == config.lastSetPoints &&
                probe.mustWinByTwo            == config.mustWinByTwo &&
                probe.changeSideEvery         == config.changeSideEvery &&
                probe.changeSideEveryTiebreak == config.changeSideEveryTiebreak &&
                probe.changeSideEachSet       == config.changeSideEachSet) {
                return p;
            }
        }
        return PRESET_CUSTOM;
    }

    // Next preset when cycling with START. "Custom" is skipped: choosing it
    // changes nothing, it only appears when the rules were edited by hand.
    static function nextPreset(current as Number) as Number {
        var next = current + 1;
        return (next >= presetCount()) ? PRESET_CUSTOM + 1 : next;
    }
}