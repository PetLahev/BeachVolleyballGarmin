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

    function initialize(line1 as String, line2 as String) {
        View.initialize();
        _line1 = line1;
        _line2 = line2;
    }

    function onLayout(dc as Graphics.Dc) as Void { }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(AppColors.COLOR_BG, AppColors.COLOR_BG);
        dc.clear();

        var w  = dc.getWidth();
        var h  = dc.getHeight();
        var cx = w / 2;

        // ── Confirm icon + label (top right) ───────────────────────
        var confirmIcon = WatchUi.loadResource(Rez.Drawables.ConfirmIcon)
            as WatchUi.BitmapResource;
        if (confirmIcon != null) {
            dc.drawBitmap(w - AppLayout.CONFIRM_ICON_FROM_RIGHT, AppLayout.CONFIRM_ICON_Y, confirmIcon);
        }
        dc.setColor(AppColors.COLOR_CONFIRM, AppColors.COLOR_BG);
        dc.drawText(w - AppLayout.CONFIRM_TEXT_FROM_RIGHT, AppLayout.CONFIRM_TEXT_Y, Graphics.FONT_TINY,
            WatchUi.loadResource(Rez.Strings.ConfirmString) as String,
            Graphics.TEXT_JUSTIFY_RIGHT);

        // ── Question text (center) ──────────────────────────────────
        dc.setColor(AppColors.COLOR_WHITE, AppColors.COLOR_BG);
        dc.drawText(cx, h / 2 + AppLayout.CONFIRM_Q1_CY, Graphics.FONT_SMALL,
            _line1,
            Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx, h / 2 + AppLayout.CONFIRM_Q2_CY, Graphics.FONT_SMALL,
            _line2,
            Graphics.TEXT_JUSTIFY_CENTER);

        // ── Cancel icon + label (bottom left) ──────────────────────
        var cancelIcon = WatchUi.loadResource(Rez.Drawables.CancelIcon)
            as WatchUi.BitmapResource;
        if (cancelIcon != null) {
            dc.drawBitmap(AppLayout.CANCEL_ICON_X, h - AppLayout.CANCEL_ICON_FROM_BOT, cancelIcon);
        }
        dc.setColor(AppColors.COLOR_CANCEL, AppColors.COLOR_BG);
        dc.drawText(AppLayout.CANCEL_TEXT_X, h - AppLayout.CANCEL_TEXT_FROM_BOT, Graphics.FONT_TINY,
            WatchUi.loadResource(Rez.Strings.CancelString) as String,
            Graphics.TEXT_JUSTIFY_LEFT);
    }
}
