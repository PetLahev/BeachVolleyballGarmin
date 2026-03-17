// SplashView.mc
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Timer;
import Toybox.Lang;

class SplashView extends WatchUi.View {

    private var _timer as Timer.Timer;
    private var _ctrl  as MatchController;

    private const COLOR_BG    = 0x000000;
    private const COLOR_AMBER = 0xFFBB00;
    private const COLOR_WHITE = 0xFFFFFF;
    private const COLOR_GRAY  = 0x888888;

    function initialize(ctrl as MatchController) {
        View.initialize();
        _ctrl  = ctrl;
        _timer = new Timer.Timer();
    }

    function onShow() as Void {
        // Auto-dismiss after 2 seconds
        _timer.start(method(:onTimerExpired), 2000, false);
    }

    function onHide() as Void {
        _timer.stop();
    }

    function onTimerExpired() as Void {
        // Pop splash and push settings
        var settingsView     = new SettingsView(_ctrl);
        var settingsDelegate = new SettingsDelegate(settingsView, _ctrl);
        WatchUi.switchToView(settingsView, settingsDelegate, WatchUi.SLIDE_IMMEDIATE);
    }

    function onLayout(dc as Graphics.Dc) as Void { }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(COLOR_BG, COLOR_BG);
        dc.clear();

        var w  = dc.getWidth();
        var h  = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;

        // ── Logo image ─────────────────────────────────────────────
        var logo = WatchUi.loadResource(Rez.Drawables.SplashLogo) as WatchUi.BitmapResource;
        if (logo != null) {
            // Center the image — assuming 80x80px logo
            dc.drawBitmap(cx - 40, cy - 70, logo);
        }

        // ── App name ───────────────────────────────────────────────
        dc.setColor(COLOR_AMBER, COLOR_BG);
        dc.drawText(cx, cy - 10, Graphics.FONT_MEDIUM,
            WatchUi.loadResource(Rez.Strings.AppName) as String,
            Graphics.TEXT_JUSTIFY_CENTER);

        // ── Tagline ────────────────────────────────────────────────
        dc.setColor(COLOR_WHITE, COLOR_BG);
        dc.drawText(cx, cy + 22, Graphics.FONT_TINY,
            "Beach Volleyball Tracker",
            Graphics.TEXT_JUSTIFY_CENTER);

        // ── Version ────────────────────────────────────────────────
        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawText(cx, cy + 46, Graphics.FONT_XTINY,
            "v" + (WatchUi.loadResource(Rez.Strings.AppVersion) as String),
            Graphics.TEXT_JUSTIFY_CENTER);

        // ── Author ─────────────────────────────────────────────────
        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawText(cx, h - 30, Graphics.FONT_XTINY,
            WatchUi.loadResource(Rez.Strings.AppAuthor) as String,
            Graphics.TEXT_JUSTIFY_CENTER);
    }
}

class SplashDelegate extends WatchUi.BehaviorDelegate {

    private var _view as SplashView;
    private var _ctrl as MatchController;

    function initialize(view as SplashView, ctrl as MatchController) {
        BehaviorDelegate.initialize();
        _view = view;
        _ctrl = ctrl;
    }

    // Any button press skips splash immediately
    function onSelect() as Boolean {
        _skip();
        return true;
    }

    function onBack() as Boolean {
        _skip();
        return true;
    }

    function onNextPage() as Boolean {
        _skip();
        return true;
    }

    function onPreviousPage() as Boolean {
        _skip();
        return true;
    }

    private function _skip() as Void {
        var settingsView     = new SettingsView(_ctrl);
        var settingsDelegate = new SettingsDelegate(settingsView, _ctrl);
        WatchUi.switchToView(settingsView, settingsDelegate, WatchUi.SLIDE_IMMEDIATE);
    }
}