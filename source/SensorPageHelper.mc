// SensorPageHelper.mc
// Shared sensor page rendering used by both StatsView and SummaryView
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

class SensorPageHelper {

    private const COLOR_BG    = 0x000000;
    private const COLOR_GRAY  = 0x888888;
    private const COLOR_AMBER = 0xFFBB00;
    private const COLOR_RED   = 0xFF0000;
    private const COLOR_BLUE  = 0x3399FF;

    // ── Calories page ──────────────────────────────────────────────
    function drawCaloriesPage(dc as Graphics.Dc, w as Number,
                               h as Number, cx as Number,
                               calories as Number) as Void {
        drawSensorPage(dc, w, h, cx,
            "CALORIES",
            calories.toString(),
            "kcal",
            COLOR_AMBER,
            Rez.Drawables.CaloriesIcon);
    }

    // ── Distance page ──────────────────────────────────────────────
    function drawDistancePage(dc as Graphics.Dc, w as Number,
                               h as Number, cx as Number,
                               distanceM as Float) as Void {
        var distStr = (distanceM >= 1000.0f)
            ? (distanceM / 1000.0f).format("%.2f")
            : distanceM.format("%.0f");
        var unit = (distanceM >= 1000.0f) ? "km" : "m";
        drawSensorPage(dc, w, h, cx,
            "DISTANCE",
            distStr,
            unit,
            COLOR_BLUE,
            Rez.Drawables.DistanceIcon);
    }

    // ── Heart rate page ────────────────────────────────────────────
    function drawHRPage(dc as Graphics.Dc, w as Number,
                         h as Number, cx as Number,
                         heartRate as Number) as Void {
        var hrStr = (heartRate > 0) ? heartRate.toString() : "--";
        drawSensorPage(dc, w, h, cx,
            "HEART RATE",
            hrStr,
            "bpm",
            COLOR_RED,
            Rez.Drawables.HeartIcon);
    }

    // ── Shared layout ──────────────────────────────────────────────
    function drawSensorPage(dc as Graphics.Dc, w as Number,
                             h as Number, cx as Number,
                             label as String, value as String,
                             unit as String, color as Number,
                             iconRes as ResourceId) as Void {
        var cy = h / 2;

        // Icon
        var icon = WatchUi.loadResource(iconRes) as WatchUi.BitmapResource;
        if (icon != null) {
            dc.drawBitmap(cx - 8, cy - 80, icon);
        }

        // Label above
        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawText(cx, cy - 58, Graphics.FONT_TINY,
            label, Graphics.TEXT_JUSTIFY_CENTER);

        // Big number centered
        dc.setColor(color, COLOR_BG);
        dc.drawText(cx, cy - 30, Graphics.FONT_NUMBER_HOT,
            value, Graphics.TEXT_JUSTIFY_CENTER);

        // Unit below
        dc.setColor(COLOR_GRAY, COLOR_BG);
        dc.drawText(cx, cy + 52, Graphics.FONT_SMALL,
            unit, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // ── Page dots ──────────────────────────────────────────────────
    function drawPageDots(dc as Graphics.Dc, cx as Number, y as Number,
                           currentPage as Number, totalPages as Number) as Void {
        var spacing = 12;
        var startX  = cx - (totalPages * spacing) / 2;
        for (var i = 0; i < totalPages; i++) {
            if (i == currentPage) {
                dc.setColor(COLOR_AMBER, COLOR_BG);
                dc.fillCircle(startX + i * spacing, y, 4);
            } else {
                dc.setColor(0x444444, COLOR_BG);
                dc.fillCircle(startX + i * spacing, y, 2);
            }
        }
    }
}