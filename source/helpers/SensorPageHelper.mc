// SensorPageHelper.mc
// Shared sensor page rendering used by both StatsView and SummaryView
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

class SensorPageHelper {

    // ── Calories page ──────────────────────────────────────────────
    function drawCaloriesPage(dc as Graphics.Dc, w as Number,
                               h as Number, cx as Number,
                               calories as Number) as Void {
        drawSensorPage(dc, w, h, cx,
            "CALORIES",
            calories.toString(),
            "kcal",
            AppColors.COLOR_AMBER,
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
            AppColors.COLOR_BLUE,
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
            AppColors.COLOR_RED,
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
            dc.drawBitmap(cx + AppLayout.SENSOR_ICON_CX, cy + AppLayout.SENSOR_ICON_CY, icon);
        }

        // Label above
        dc.setColor(AppColors.COLOR_GRAY, AppColors.COLOR_BG);
        dc.drawText(cx, cy + AppLayout.SENSOR_LABEL_CY, Graphics.FONT_TINY,
            label, Graphics.TEXT_JUSTIFY_CENTER);

        // Big number centered
        dc.setColor(color, AppColors.COLOR_BG);
        dc.drawText(cx, cy + AppLayout.SENSOR_VALUE_CY, Graphics.FONT_NUMBER_HOT,
            value, Graphics.TEXT_JUSTIFY_CENTER);

        // Unit below
        dc.setColor(AppColors.COLOR_GRAY, AppColors.COLOR_BG);
        dc.drawText(cx, cy + AppLayout.SENSOR_UNIT_CY, Graphics.FONT_SMALL,
            unit, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // ── Page dots ──────────────────────────────────────────────────
    function drawPageDots(dc as Graphics.Dc, cx as Number, y as Number,
                           currentPage as Number, totalPages as Number) as Void {
        var spacing = 12;
        var startX  = cx - (totalPages * spacing) / 2;
        for (var i = 0; i < totalPages; i++) {
            if (i == currentPage) {
                dc.setColor(AppColors.COLOR_AMBER, AppColors.COLOR_BG);
                dc.fillCircle(startX + i * spacing, y, 4);
            } else {
                dc.setColor(AppColors.COLOR_DOT_IDLE, AppColors.COLOR_BG);
                dc.fillCircle(startX + i * spacing, y, 2);
            }
        }
    }
}
