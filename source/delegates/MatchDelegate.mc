// MatchDelegate.mc
// Handles button input on Fenix 7S during an active match
//
// Button mapping (Fenix 7S physical buttons):
//   UP (top-left)    → Point for Team A
//   DOWN (bot-left)  → Point for Team B
//   START (top-right)→ Live stats; on the set-end banner: confirm the set
//   BACK (bot-right) → Undo last point; on the set-end banner: undo the
//                      winning point; at 0:0 before the first point: leave
//   MENU (long UP)   → Open in-match menu (adjust serve / end match)
//
// On the set-end banner UP / DOWN / START all confirm, BACK always undoes.
//
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

class MatchDelegate extends WatchUi.BehaviorDelegate {

    private var _ctrl as MatchController;

    function initialize(ctrl as MatchController) {
        BehaviorDelegate.initialize();
        _ctrl = ctrl;
    }

    // UP → Team A scores
    function onPreviousPage() as Boolean {
        if (_ctrl.setJustEnded) { return _confirmSetEnd(); }
        _ctrl.addPointA();
        return true;
    }

    // DOWN → Team B scores
    function onNextPage() as Boolean {
        if (_ctrl.setJustEnded) { return _confirmSetEnd(); }
        _ctrl.addPointB();
        return true;
    }

    // START → confirm set end, otherwise open live stats
    function onSelect() as Boolean {
        if (_ctrl.setJustEnded) { return _confirmSetEnd(); }
        var statsView = new StatsView(_ctrl);
        WatchUi.pushView(statsView, new StatsDelegate(statsView), WatchUi.SLIDE_LEFT);
        return true;
    }

    // BACK → step back one state
    function onBack() as Boolean {
        if (_ctrl.setJustEnded) {
            _ctrl.cancelSetEnd();
        } else if (_ctrl.canUndo()) {
            _ctrl.undoLastPoint();
        } else if (_ctrl.isMatchUntouched()) {
            // Nothing played yet: offer a way out instead of a dead button
            pushAbandonMatchConfirm(_ctrl);
        }
        return true;
    }

    private function _confirmSetEnd() as Boolean {
        _ctrl.confirmSetEnd();
        if (_ctrl.matchFinished) {
            var summaryView = new SummaryView(_ctrl);
            WatchUi.pushView(summaryView, new SummaryDelegate(summaryView, _ctrl), WatchUi.SLIDE_UP);
        }
        return true;
    }

    function onSwipe(swipeEvent as WatchUi.SwipeEvent) as Boolean {
        return _ctrl.touchDisabled; // true = consume the event, do nothing
    }

    // A stray tap must not confirm a set either
    function onTap(clickEvent as WatchUi.ClickEvent) as Boolean {
        return _ctrl.touchDisabled;
    }

    // MENU (long UP press) → in-match menu
    function onMenu() as Boolean {
        var menu = new WatchUi.Menu2({ :title => WatchUi.loadResource(Rez.Strings.MatchMenu) as String });
        menu.addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.AdjustServeString) as String, "", :adjust_serve, {}));
        menu.addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.VibrationSetting) as String, WatchUi.loadResource(Rez.Strings.HapticFeedback) as String, :toggle_vibe, {}));
        menu.addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.EndMatch) as String, WatchUi.loadResource(Rez.Strings.SaveAndExit) as String, :end_match, {}));
        menu.addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.NewMatch) as String, "reset", :new_match, {}));
        menu.setFocus(0); // Adjust Serve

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
        } else if (id == :end_match) {
            WatchUi.popView(WatchUi.SLIDE_DOWN); // close menu
            var confirmView = new ConfirmCancelView(
                WatchUi.loadResource(Rez.Strings.EndMatchConfirmLine1) as String,
                WatchUi.loadResource(Rez.Strings.EndMatchConfirmLine2) as String
            );
            WatchUi.pushView(confirmView, new MatchConfirmDelegate(_ctrl, true), WatchUi.SLIDE_UP);
        } else if (id == :new_match) {
            WatchUi.popView(WatchUi.SLIDE_DOWN); // close menu
            pushAbandonMatchConfirm(_ctrl);
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}

// "Abandon match without save?" dialog shown on top of MatchView
function pushAbandonMatchConfirm(ctrl as MatchController) as Void {
    var confirmView = new ConfirmCancelView(
        WatchUi.loadResource(Rez.Strings.NewMatchConfirmLine1) as String,
        WatchUi.loadResource(Rez.Strings.NewMatchConfirmLine2) as String
    );
    WatchUi.pushView(confirmView, new MatchConfirmDelegate(ctrl, false), WatchUi.SLIDE_UP);
}

// ── Confirm/cancel delegate for end-match and new-match dialogs ────────────
// save=true  → save session and return to settings
// save=false → discard session and return to settings
class MatchConfirmDelegate extends WatchUi.BehaviorDelegate {

    private var _ctrl as MatchController;
    private var _save as Boolean;

    function initialize(ctrl as MatchController, save as Boolean) {
        BehaviorDelegate.initialize();
        _ctrl = ctrl;
        _save = save;
    }

    // SELECT → Confirm
    function onSelect() as Boolean {
        if (_save) { _ctrl.saveSession(); }
        else       { _ctrl.discardSession(); }
        WatchUi.popView(WatchUi.SLIDE_DOWN); // pop ConfirmCancelView → MatchView
        WatchUi.popView(WatchUi.SLIDE_DOWN); // pop MatchView → original SettingsView
        return true;
    }

    // DOWN / BACK → Cancel
    function onNextPage() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }
}
