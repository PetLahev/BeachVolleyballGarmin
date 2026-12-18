// ConfirmCancelView.mc
// Generic two-line confirm / cancel dialog.
//
// Usage:
//   var view     = new ConfirmCancelView(line1, line2);
//   var delegate = new MyConfirmDelegate();
//   WatchUi.pushView(view, delegate, WatchUi.SLIDE_UP);
//
// Button mapping expected by the paired delegate:
//   SELECT (START/STOP) → confirm action
//   DOWN / BACK         → cancel / dismiss
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

class ConfirmCancelView extends WatchUi.View {

    private var _line1 as String;
    private var _line2 as String;

    // Loaded once: during a match this view is redrawn every second
    private var _confirmIcon as WatchUi.BitmapResource;
    private var _cancelIcon  as WatchUi.BitmapResource;
    private var _strConfirm  as String;
    private var _strCancel   as String;

    function initialize(line1 as String, line2 as String) {
        View.initialize();
        _line1 = line1;
        _line2 = line2;
        _confirmIcon = WatchUi.loadResource(Rez.Drawables.ConfirmIcon) as WatchUi.BitmapResource;
        _cancelIcon  = WatchUi.loadResource(Rez.Drawables.CancelIcon) as WatchUi.BitmapResource;
        _strConfirm  = WatchUi.loadResource(Rez.Strings.ConfirmString) as String;
        _strCancel   = WatchUi.loadResource(Rez.Strings.CancelString) as String;
    }

    function onLayout(dc as Graphics.Dc) as Void { }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(AppColors.COLOR_BG, AppColors.COLOR_BG);
        dc.clear();

        var w  = dc.getWidth();
        var h  = dc.getHeight();
        var cx = w / 2;

        // ── Confirm icon + label (top right) ───────────────────────
        dc.drawBitmap(w - AppLayout.CONFIRM_ICON_FROM_RIGHT, AppLayout.CONFIRM_ICON_Y, _confirmIcon);
        dc.setColor(AppColors.COLOR_CONFIRM, AppColors.COLOR_BG);
        dc.drawText(w - AppLayout.CONFIRM_TEXT_FROM_RIGHT, AppLayout.CONFIRM_TEXT_Y, Graphics.FONT_TINY,
            _strConfirm, Graphics.TEXT_JUSTIFY_RIGHT);

        // ── Question text (center) ──────────────────────────────────
        dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
        dc.drawText(cx, h / 2 + AppLayout.CONFIRM_Q1_CY, Graphics.FONT_SMALL,
            _line1, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx, h / 2 + AppLayout.CONFIRM_Q2_CY, Graphics.FONT_SMALL,
            _line2, Graphics.TEXT_JUSTIFY_CENTER);

        // ── Cancel icon + label (bottom left) ──────────────────────
        dc.drawBitmap(AppLayout.CANCEL_ICON_X, h - AppLayout.CANCEL_ICON_FROM_BOT, _cancelIcon);
        dc.setColor(AppColors.COLOR_CANCEL, AppColors.COLOR_BG);
        dc.drawText(AppLayout.CANCEL_TEXT_X, h - AppLayout.CANCEL_TEXT_FROM_BOT, Graphics.FONT_TINY,
            _strCancel, Graphics.TEXT_JUSTIFY_LEFT);
    }
}
