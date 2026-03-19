// MatchPresets.mc
// Predefined match configurations
import Toybox.Lang;
import Toybox.System;


const PRESET_CUSTOM = 0;
const PRESET_BEACH  = 1;
const PRESET_3_15 = 2;
const PRESET_2_15 = 3;
const PRESET_1_21 = 4;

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
                config.changeSideEachSet       = true;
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
                config.changeSideEachSet       = true;
                break;
            // PRESET_CUSTOM — do nothing, keep whatever user set
        }
    }

    static function presetName(preset as Number) as String {
        switch (preset) {
            case PRESET_BEACH:  return "Beach Standard";
            case PRESET_3_15:   return "5 sets 15pts";
            case PRESET_2_15:   return "3 sets 15/11pts";
            case PRESET_1_21:   return "1 set 21pts";
            default:            return "Custom";
        }
    }

    static function presetCount() as Number {
        return 5; // ADJUST when changed!
    }
}