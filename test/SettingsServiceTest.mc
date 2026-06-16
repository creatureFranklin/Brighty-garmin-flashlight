import Toybox.Test;
import Toybox.Lang;
import Toybox.Graphics;
import Toybox.Application;

// =============================================================================
// SettingsService — color composition (_composeSelectedColors / getSelectedColors)
//
// The function assembles the runtime color sequence from five boolean properties:
//   colorWhite, colorGreen, colorRed, colorOrange, colorYellow
//
// Rules:
//   • If no color is selected, WHITE is forced.
//   • WHITE selected + hi-color device  → [WHITE, 0xBFBFBF, 0x808080, …, BLACK]
//   • WHITE selected + low-color device → [WHITE, …, BLACK]  (no gray shades)
//   • BLACK is always the last element.
//   • No duplicates.
//
// We control the low/hi-color branch by directly writing to the module-level
// cache variable UtilsColorCompat._isLowColor before each test.
// We control which colors are "selected" via Application.Properties.setValue().
// =============================================================================

// Helper: put properties and color-compat cache into a known state.
function _setColorProps(white as Boolean, green as Boolean, red as Boolean,
                        orange as Boolean, yellow as Boolean, isLow as Boolean) as Void {
    Application.Properties.setValue("colorWhite",  white);
    Application.Properties.setValue("colorGreen",  green);
    Application.Properties.setValue("colorRed",    red);
    Application.Properties.setValue("colorOrange", orange);
    Application.Properties.setValue("colorYellow", yellow);
    UtilsColorCompat._isLowColor = isLow; // bypass the probe for determinism
}

// --- BLACK is always the last color ---

(:test)
function testComposeBlackAlwaysLast(logger as Test.Logger) as Boolean {
    _setColorProps(true, false, false, false, false, true);
    var colors = SettingsService.getSelectedColors();
    Test.assert(colors.size() > 0);
    Test.assert(colors[colors.size() - 1] == Graphics.COLOR_BLACK);
    return true;
}

(:test)
function testComposeBlackAlwaysLastMultipleColors(logger as Test.Logger) as Boolean {
    _setColorProps(true, true, true, false, false, true);
    var colors = SettingsService.getSelectedColors();
    Test.assert(colors[colors.size() - 1] == Graphics.COLOR_BLACK);
    return true;
}

// --- WHITE only, hi-color: three brightness levels before BLACK ---

(:test)
function testComposeWhiteOnlyHiColorFourEntries(logger as Test.Logger) as Boolean {
    _setColorProps(true, false, false, false, false, false);
    var colors = SettingsService.getSelectedColors();
    // [WHITE, 0xBFBFBF, 0x808080, BLACK]
    Test.assert(colors.size() == 4);
    return true;
}

(:test)
function testComposeWhiteOnlyHiColorOrder(logger as Test.Logger) as Boolean {
    _setColorProps(true, false, false, false, false, false);
    var colors = SettingsService.getSelectedColors();
    Test.assert(colors[0] == Graphics.COLOR_WHITE);
    Test.assert(colors[1] == 0xbfbfbf); // 75% gray
    Test.assert(colors[2] == 0x808080); // 50% gray
    Test.assert(colors[3] == Graphics.COLOR_BLACK);
    return true;
}

// --- WHITE only, low-color: no gray shades injected ---

(:test)
function testComposeWhiteOnlyLowColorTwoEntries(logger as Test.Logger) as Boolean {
    _setColorProps(true, false, false, false, false, true);
    var colors = SettingsService.getSelectedColors();
    // [WHITE, BLACK]
    Test.assert(colors.size() == 2);
    return true;
}

(:test)
function testComposeWhiteOnlyLowColorOrder(logger as Test.Logger) as Boolean {
    _setColorProps(true, false, false, false, false, true);
    var colors = SettingsService.getSelectedColors();
    Test.assert(colors[0] == Graphics.COLOR_WHITE);
    Test.assert(colors[1] == Graphics.COLOR_BLACK);
    return true;
}

// --- No colors selected → forced WHITE fallback ---

(:test)
function testComposeNoneSelectedFallsBackToWhite(logger as Test.Logger) as Boolean {
    _setColorProps(false, false, false, false, false, true);
    var colors = SettingsService.getSelectedColors();
    Test.assert(colors[0] == Graphics.COLOR_WHITE);
    return true;
}

(:test)
function testComposeNoneSelectedHasBlackLast(logger as Test.Logger) as Boolean {
    _setColorProps(false, false, false, false, false, true);
    var colors = SettingsService.getSelectedColors();
    Test.assert(colors[colors.size() - 1] == Graphics.COLOR_BLACK);
    return true;
}

// --- WHITE + RED, hi-color: grays injected after white, red appended ---

(:test)
function testComposeWhiteAndRedHiColorFiveEntries(logger as Test.Logger) as Boolean {
    _setColorProps(true, false, true, false, false, false);
    var colors = SettingsService.getSelectedColors();
    // [WHITE, 0xBFBFBF, 0x808080, RED, BLACK]
    Test.assert(colors.size() == 5);
    return true;
}

(:test)
function testComposeWhiteAndRedHiColorOrder(logger as Test.Logger) as Boolean {
    _setColorProps(true, false, true, false, false, false);
    var colors = SettingsService.getSelectedColors();
    Test.assert(colors[0] == Graphics.COLOR_WHITE);
    Test.assert(colors[1] == 0xbfbfbf);
    Test.assert(colors[2] == 0x808080);
    Test.assert(colors[3] == Graphics.COLOR_RED);
    Test.assert(colors[4] == Graphics.COLOR_BLACK);
    return true;
}

// --- RED only (no white), low-color: no grays, starts with red ---

(:test)
function testComposeRedOnlyLowColor(logger as Test.Logger) as Boolean {
    _setColorProps(false, false, true, false, false, true);
    var colors = SettingsService.getSelectedColors();
    // [RED, BLACK]
    Test.assert(colors.size() == 2);
    Test.assert(colors[0] == Graphics.COLOR_RED);
    Test.assert(colors[1] == Graphics.COLOR_BLACK);
    return true;
}

// --- No duplicates in any combination ---

(:test)
function testComposeNoDuplicatesWhiteHiColor(logger as Test.Logger) as Boolean {
    _setColorProps(true, false, false, false, false, false);
    var colors = SettingsService.getSelectedColors();
    for (var i = 0; i < colors.size(); i += 1) {
        for (var j = i + 1; j < colors.size(); j += 1) {
            Test.assert(colors[i] != colors[j]);
        }
    }
    return true;
}

(:test)
function testComposeNoDuplicatesAllColorsLowColor(logger as Test.Logger) as Boolean {
    _setColorProps(true, true, true, false, true, true);
    var colors = SettingsService.getSelectedColors();
    for (var i = 0; i < colors.size(); i += 1) {
        for (var j = i + 1; j < colors.size(); j += 1) {
            Test.assert(colors[i] != colors[j]);
        }
    }
    return true;
}
