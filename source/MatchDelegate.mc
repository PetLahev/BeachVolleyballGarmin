// MatchDelegate.mc
// Handles button input on Fenix 7S during an active match
//
// Button mapping (Fenix 7S physical buttons):
//   UP (top-left)   → Point for Team A
//   DOWN (bot-left)  → Point for Team B
//   SELECT (middle)  → Confirm side change / view sub-screens
//   BACK (bot-right) → Undo last point
//   MENU (long UP)   → Open in-match menu (pause / end match)
//
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

class MatchDelegate extends WatchUi.BehaviorDelegate {

    private var _view as MatchView;
    private var _ctrl as MatchController;

    function initialize(view as MatchView, ctrl as MatchController) {
        BehaviorDelegate.initialize();
        _view = view;
        _ctrl = ctrl;
    }

    // UP → Team A scores
    function onPreviousPage() as Boolean {
        if (_ctrl.setJustEnded) {
            _ctrl.confirmSetEnd();
            // Check if match just finished after confirming set end
            if (_ctrl.matchFinished) {
                _pushSummary();
            }
        return true;
        }
        _ctrl.addPointA();
        return true;
    }

    // DOWN → Team B scores
    function onNextPage() as Boolean {
        if (_ctrl.setJustEnded) {
            _ctrl.confirmSetEnd();
            if (_ctrl.matchFinished) {
                _pushSummary();
            }
            return true;
        }
        _ctrl.addPointB();
        return true;
    }

    private function _pushSummary() as Void {
        var summaryView     = new SummaryView(_ctrl);
        var summaryDelegate = new SummaryDelegate(summaryView, _ctrl);
        WatchUi.pushView(summaryView, summaryDelegate, WatchUi.SLIDE_UP);
    }

    // SELECT → acknowledge side change OR open sub-view
    function onSelect() as Boolean {        
        var statsView = new StatsView(_ctrl);
        var statsDelegate = new StatsDelegate(statsView, _ctrl);
        WatchUi.pushView(statsView, statsDelegate, WatchUi.SLIDE_LEFT);
        return true;
    }

    // BACK → undo last point (short press)
    function onBack() as Boolean {       
        _ctrl.undoLastPoint();
        return true;
    }
 
    function onSwipe(swipeEvent as WatchUi.SwipeEvent) as Boolean {
        if (_ctrl.touchDisabled) {
            return true; // consume the event, do nothing
        }
        return false;
    }

    // MENU (long UP press) → in-match menu
    function onMenu() as Boolean {
        var touchLabel = _ctrl.touchDisabled ? 
                         WatchUi.loadResource(Rez.Strings.TouchString) as String + "Off" :
                         WatchUi.loadResource(Rez.Strings.TouchString) as String + "On";
        var menu = new WatchUi.Menu2({ :title => WatchUi.loadResource(Rez.Strings.MatchMenu) as String });
        menu.addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.Settings) as String, "", :adjust_serve, {}));
        menu.addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.VibrationSetting) as String, WatchUi.loadResource(Rez.Strings.HapticFeedback) as String, :toggle_vibe,  {}));
        menu.addItem(new WatchUi.MenuItem(touchLabel, WatchUi.loadResource(Rez.Strings.ScreenInputText) as String, :toggle_touch, {}));
        menu.addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.EndMatch) as String, WatchUi.loadResource(Rez.Strings.SaveAndExit) as String, :end_match, {}));
        menu.addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.NewMatch) as String,  "reset",      :new_match,  {}));
        
        // Preselect based on match state
        if (_ctrl.matchFinished) {
            menu.setFocus(4); // New Match preselected when match is over
        } else {
            menu.setFocus(0); // Adjust Serve preselected during active match
        }

        WatchUi.pushView(menu, new InMatchMenuDelegate(_ctrl), WatchUi.SLIDE_UP);
        return true;
    }
}

// ── In-match menu handler ──────────────────────────────────────────────────
class InMatchMenuDelegate extends WatchUi.Menu2InputDelegate {

    private var _ctrl as MatchController;

    function initialize(ctrl as MatchController) {
        Menu2InputDelegate.initialize();
        _ctrl = ctrl;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :adjust_serve) {
            WatchUi.popView(WatchUi.SLIDE_DOWN); // close menu first
            var serveView = new AdjustServeView(_ctrl);
            var serveDelegate = new AdjustServeDelegate(serveView, _ctrl);
            WatchUi.pushView(serveView, serveDelegate, WatchUi.SLIDE_LEFT);
        } else if (id == :toggle_vibe) {
            _ctrl.vibrationEnabled = !_ctrl.vibrationEnabled;
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        } else if (id == :toggle_touch) {
            _ctrl.touchDisabled = !_ctrl.touchDisabled;
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        } else if (id == :end_match) {
             // Show confirmation dialog
             WatchUi.popView(WatchUi.SLIDE_DOWN); // close menu
            var confirmView = new EndMatchConfirmView();
            var confirmDelegate = new EndMatchConfirmDelegate(_ctrl);
            WatchUi.pushView(confirmView, confirmDelegate, WatchUi.SLIDE_UP);
        } else if (id == :new_match) {
            // Pop match view AND menu → back to settings
            WatchUi.popView(WatchUi.SLIDE_DOWN);
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}

class EndMatchConfirmView extends WatchUi.View {

    private const COLOR_BG    = 0x000000;
    private const COLOR_WHITE = 0xFFFFFF;
    private const COLOR_RED   = 0xFF0000;
    private const COLOR_GRAY  = 0x888888;
    private const COLOR_GREEN = 0x00FF00;

    function initialize() { View.initialize(); }
    function onLayout(dc as Graphics.Dc) as Void { }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(COLOR_BG, COLOR_BG);
        dc.clear();

        var w  = dc.getWidth();
        var h  = dc.getHeight();
        var cx = w / 2;

        // Question
        dc.setColor(COLOR_WHITE, COLOR_BG);
        dc.drawText(cx, 60, Graphics.FONT_SMALL,
            "End match", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx, 90, Graphics.FONT_SMALL,
            "and save?", Graphics.TEXT_JUSTIFY_CENTER);

        // Divider
        dc.setColor(0x333333, COLOR_BG);
        dc.drawLine(20, 130, w - 20, 130);

        // UP = Cancel
        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawText(cx, 140, Graphics.FONT_TINY,
            "UP = Cancel", Graphics.TEXT_JUSTIFY_CENTER);

        // DOWN = Confirm
        dc.setColor(COLOR_GREEN, COLOR_BG);
        dc.drawText(cx, 165, Graphics.FONT_TINY,
            "DOWN = Confirm", Graphics.TEXT_JUSTIFY_CENTER);

        // BACK = Cancel hint
        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawText(cx, h - 30, Graphics.FONT_XTINY,
            "BACK to return", Graphics.TEXT_JUSTIFY_CENTER);
    }
}

class EndMatchConfirmDelegate extends WatchUi.BehaviorDelegate {

    private var _ctrl as MatchController;

    function initialize(ctrl as MatchController) {
        BehaviorDelegate.initialize();
        _ctrl = ctrl;
    }

    // UP → Cancel
    function onPreviousPage() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }

    // DOWN → Confirm end match
    function onNextPage() as Boolean {
        _ctrl.endMatch(0);
        // Clear entire stack back to settings
        var settingsView     = new SettingsView(_ctrl);
        var settingsDelegate = new SettingsDelegate(settingsView, _ctrl);
        WatchUi.switchToView(settingsView, settingsDelegate, WatchUi.SLIDE_DOWN);
        return true;
    }

    // BACK → Cancel
    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }
}