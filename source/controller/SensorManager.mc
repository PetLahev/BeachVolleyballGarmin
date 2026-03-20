// SensorManager.mc
// Encapsulates heart rate, GPS distance accumulation, and calorie tracking.
import Toybox.Lang;
import Toybox.Sensor;
import Toybox.Position;
import Toybox.Activity;
import Toybox.Math;

class SensorManager {

    var heartRate      as Number = 0;
    var calories       as Number = 0;
    var distanceM      as Float  = 0.0f;
    var lastPosition   as Position.Location?;
    var positionAccumM as Float  = 0.0f;
    var gpsEnabled     as Boolean = true;

    private var _ctrl as MatchController;

    function initialize(ctrl as MatchController) {
        _ctrl = ctrl;
    }

    function start() as Void {
        Sensor.setEnabledSensors([Sensor.SENSOR_HEARTRATE]);
        Sensor.enableSensorEvents(method(:onSensorData));

        if (gpsEnabled) {
            Position.enableLocationEvents(
                Position.LOCATION_CONTINUOUS,
                method(:onPosition)
            );
        }
    }

    function stop() as Void {
        Sensor.enableSensorEvents(null);
        Position.enableLocationEvents(Position.LOCATION_DISABLE, null);
    }

    function reset() as Void {
        distanceM    = 0.0f;
        lastPosition = null;
    }

    // Sensor callback – heart rate & calories
    function onSensorData(info as Sensor.Info) as Void {
        if (info has :heartRate && info.heartRate != null) {
            heartRate = info.heartRate;
        }
        var actInfo = Activity.getActivityInfo();
        if (actInfo != null && actInfo.calories != null) {
            calories = actInfo.calories;
        }
    }

    // GPS callback – accumulate distance
    function onPosition(info as Position.Info) as Void {
        if (!gpsEnabled) { return; }
        if (info.accuracy < Position.QUALITY_USABLE) { return; }
        if (!_ctrl.matchStarted || _ctrl.matchFinished) {
            lastPosition = info.position;
            return;
        }
        if (lastPosition != null) {
            var d = _calcDistanceM(lastPosition, info.position);
            if (d > 2.0f) {
                // Only move reference point when we actually moved
                distanceM += d;
                lastPosition = info.position;
            }
            // If d <= 2.0f, keep lastPosition fixed — don't update it!
            // This prevents drift accumulation
        } else {
            lastPosition = info.position;
        }
    }

    // Simple Haversine distance (metres)
    private function _calcDistanceM(a as Position.Location, b as Position.Location) as Float {
        var la = a.toRadians();
        var lb = b.toRadians();
        var dLat = lb[0] - la[0];
        var dLon = lb[1] - la[1];
        var sinLat = Math.sin(dLat / 2.0);
        var sinLon = Math.sin(dLon / 2.0);
        var h = sinLat * sinLat + Math.cos(la[0]) * Math.cos(lb[0]) * sinLon * sinLon;
        return (2.0 * 6371000.0 * Math.asin(Math.sqrt(h))).toFloat();
    }
}
