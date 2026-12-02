using Toybox.Application as App;
using Toybox.Graphics as Gfx;
using Toybox.System;
using Toybox.WatchUi;
import Toybox.Attention;
import Toybox.Lang;

module Utils {
    function _t(resource as Lang.ResourceId) {
        return WatchUi.loadResource(resource);
    }

    function min(a as Number, b as Number) {
        return a < b ? a : b;
    }

    function joinArray(arr as Array?, sep as Lang.String) as String {
        var out = "";
        if (arr == null) {
            return out;
        }

        for (var i = 0; i < arr.size(); i += 1) {
            if (i > 0) {
                out += sep;
            }
            out += arr[i];
        }
        return out;
    }

    function concatenateArray(arrays as Array<Array?>?) as Array {
        var result = [] as Array;

        if (arrays == null) {
            return result;
        }

        for (var i = 0; i < arrays.size(); i += 1) {
            var arr = arrays[i];
            if (arr != null) {
                for (var j = 0; j < arr.size(); j += 1) {
                    result.add(arr[j]);
                }
            }
        }

        return result;
    }

    function containsArray(arr as Array?, value as Number) as Boolean {
        if (arr == null) {
            return false;
        }
        for (var i = 0; i < arr.size(); i += 1) {
            if (arr[i] == value) {
                return true;
            }
        }
        return false;
    }

    function indexOfArray(arr as Array?, value as Number) as Number {
        if (arr == null) {
            return -1;
        }
        for (var i = 0; i < arr.size(); i += 1) {
            var v = arr[i];
            if (v == value) {
                return i;
            }
        }
        return -1;
    }

    // True on AMOLED devices where Attention.backlight() throws if the display
    // is held on too long (~1 min), see Toybox.Attention docs.
    function hasBurnInProtection() as Boolean {
        var s = System.getDeviceSettings();
        return (s has :requiresBurnInProtection) && s.requiresBurnInProtection == true;
    }

    // Function to turn on the backlight with a safe fallback
    function turnOnBacklight(maxPower as Float, level as Number) as Void {
        // Some devices (e.g. lower-end Edge models) have no backlight API.
        // Guard with `has` so the calls are only compiled in where supported.
        if (!(Attention has :backlight)) {
            return;
        }

        // AMOLED devices with burn-in protection (e.g. vivoactive 5): a single
        // plain on-request only; brightness levels and retries are skipped.
        if (hasBurnInProtection()) {
            try {
                Attention.backlight(true);
            } catch (e) {}
            return;
        }

        // Prepare three brightness levels
        var intensityArray = [
            maxPower / 3.0, // low intensity (1/3 power)
            (maxPower * 2.0) / 3.0, // medium intensity (2/3 power)
            maxPower, // high intensity (full power)
        ];

        var failed = false;

        // Try the "newer" method first (with brightness levels)
        try {
            // level is the index 0, 1, or 2 → pick intensity from array
            Attention.backlight(intensityArray[level]);
        } catch (e) {
            // If device doesn't support brightness values, mark as failed
            failed = true;
        }

        // If the first attempt failed → use the older method (just ON/OFF)
        if (failed) {
            try {
                Attention.backlight(true); // turn on with default brightness
            } catch (e) {
                // If this fails too, ignore it → app must not crash
            }
        }
    }
}
