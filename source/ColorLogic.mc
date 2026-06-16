import Toybox.Lang;
import Toybox.Graphics;

// Shared view-independent logic extracted from FlashlightView / FlashingView
// for testability. Both views delegate to this module.
module ColorLogic {

    // Returns the appropriate foreground (text / hint) color to contrast against
    // the given background. Light backgrounds receive black; everything else white.
    function contrastColor(bg as Number) as Number {
        if (bg == 0xffffff) { return Graphics.COLOR_BLACK; } // white bg
        if (bg == 0xcccccc) { return Graphics.COLOR_BLACK; } // light-gray bg
        if (bg == 0x999999) { return Graphics.COLOR_WHITE; } // mid-gray bg
        if (bg == Graphics.COLOR_RED)   { return Graphics.COLOR_WHITE; }
        if (bg == Graphics.COLOR_BLACK) { return Graphics.COLOR_WHITE; }
        return Graphics.COLOR_WHITE; // green, yellow, orange, etc.
    }

    // Builds the timed on/off step sequence for the given flashing mode.
    // Each step is [isOn as Boolean, durationUnits as Number].
    // One unit = 250 ms (UNIT_MS in FlashingView).
    //
    // :sos  → ITU Morse SOS (... --- ...) with a 7-unit word gap
    //         18 steps, total 34 units = 8 500 ms per cycle
    // other → simple strobe (1 unit ON / 1 unit OFF)
    function buildPattern(mode as Symbol) as Array<Array> {
        if (mode == :sos) {
            return [
                // S: dot dot dot
                [true, 1], [false, 1], [true, 1], [false, 1], [true, 1], [false, 3],
                // O: dash dash dash
                [true, 3], [false, 1], [true, 3], [false, 1], [true, 3], [false, 3],
                // S: dot dot dot  +  word gap before cycling
                [true, 1], [false, 1], [true, 1], [false, 1], [true, 1], [false, 7],
            ];
        }
        // Default: simple strobe
        return [[true, 1], [false, 1]];
    }

}
