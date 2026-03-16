// BeachVolleyballApp.mc
// Main application entry point
import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class BeachVolleyballApp extends Application.AppBase {

    private var _matchController as MatchController;

    function initialize() {
        AppBase.initialize();
        _matchController = new MatchController();
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {
        _matchController.initSensors();
    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
        _matchController.stopSensors();
        _matchController.saveSession();
    }

    // Return the initial view of your application here
    function getInitialView() as [Views] or [Views, InputDelegates] {
        // Start with settings screen so user configures the match
        var settingsView = new SettingsView(_matchController);
        var settingsDelegate = new SettingsDelegate(settingsView, _matchController);
        return [settingsView, settingsDelegate];
    }

}
