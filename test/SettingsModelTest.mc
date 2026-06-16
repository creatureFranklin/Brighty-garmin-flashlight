import Toybox.Test;
import Toybox.Lang;
import Toybox.Graphics;
import Toybox.Application;

// =============================================================================
// SettingsModel.colorsSummaryLabel
//
// The method matches each of the 5 base colors (colorValues) against the
// runtime color array returned by SettingsService.getSelectedColors(), collects
// the corresponding label strings, then formats:
//
//   0 names (unreachable in practice — WHITE is always forced) → "—"
//   1 name                                                     → "White"
//   2 names                                                    → "White, Green"
//   3+ names                                                   → "White, Green +N"
//
// colorLabels order mirrors colorValues: [WHITE, GREEN, RED, ORANGE, YELLOW].
// We read the localized labels directly from the model instance so the tests
// are locale-independent.
//
// We set UtilsColorCompat._isLowColor = true in all cases below to keep
// the result arrays small and avoid the gray shades from hi-color devices
// (which are NOT in colorValues and therefore don't affect the label anyway —
// but low-color keeps things simple and unambiguous).
// =============================================================================

// Helper reused across tests
function _setLabelColorProps(white as Boolean, green as Boolean, red as Boolean,
                              orange as Boolean, yellow as Boolean) as Void {
    Application.Properties.setValue("colorWhite",  white);
    Application.Properties.setValue("colorGreen",  green);
    Application.Properties.setValue("colorRed",    red);
    Application.Properties.setValue("colorOrange", orange);
    Application.Properties.setValue("colorYellow", yellow);
    UtilsColorCompat._isLowColor = true; // keep results small
}

// --- Single color (WHITE) → just the name ---

(:test)
function testColorsSummaryLabelSingleWhite(logger as Test.Logger) as Boolean {
    _setLabelColorProps(true, false, false, false, false);
    var model = new SettingsModel();
    var label = model.colorsSummaryLabel();
    Test.assert(label.equals(model.colorLabels[0])); // "White" (locale-independent)
    return true;
}

(:test)
function testColorsSummaryLabelSingleGreen(logger as Test.Logger) as Boolean {
    _setLabelColorProps(false, true, false, false, false);
    var model = new SettingsModel();
    var label = model.colorsSummaryLabel();
    Test.assert(label.equals(model.colorLabels[1])); // "Green"
    return true;
}

// --- Two colors → "Name1, Name2" ---

(:test)
function testColorsSummaryLabelTwoColorsWhiteGreen(logger as Test.Logger) as Boolean {
    _setLabelColorProps(true, true, false, false, false);
    var model = new SettingsModel();
    var label = model.colorsSummaryLabel();
    var expected = model.colorLabels[0] + ", " + model.colorLabels[1]; // "White, Green"
    Test.assert(label.equals(expected));
    return true;
}

(:test)
function testColorsSummaryLabelTwoColorsWhiteRed(logger as Test.Logger) as Boolean {
    _setLabelColorProps(true, false, true, false, false);
    var model = new SettingsModel();
    var label = model.colorsSummaryLabel();
    var expected = model.colorLabels[0] + ", " + model.colorLabels[2]; // "White, Red"
    Test.assert(label.equals(expected));
    return true;
}

// --- Three colors → "Name1, Name2 +1" ---

(:test)
function testColorsSummaryLabelThreeColorsAbbreviated(logger as Test.Logger) as Boolean {
    _setLabelColorProps(true, true, true, false, false);
    var model = new SettingsModel();
    var label = model.colorsSummaryLabel();
    var expected = model.colorLabels[0] + ", " + model.colorLabels[1] + " +1";
    Test.assert(label.equals(expected));
    return true;
}

// --- Four colors → "Name1, Name2 +2" ---

(:test)
function testColorsSummaryLabelFourColorsAbbreviated(logger as Test.Logger) as Boolean {
    _setLabelColorProps(true, true, true, false, true);
    var model = new SettingsModel();
    var label = model.colorsSummaryLabel();
    var expected = model.colorLabels[0] + ", " + model.colorLabels[1] + " +2";
    Test.assert(label.equals(expected));
    return true;
}

// --- Five colors → "Name1, Name2 +3" ---

(:test)
function testColorsSummaryLabelAllFiveColors(logger as Test.Logger) as Boolean {
    _setLabelColorProps(true, true, true, true, true);
    // On a low-color device COLOR_ORANGE is remapped to COLOR_RED (nearest palette
    // entry, d²=7225) and deduplicated away, so only 4 base-color names appear.
    // We force hi-color so all five originals are preserved in the color array.
    UtilsColorCompat._isLowColor = false;
    var model = new SettingsModel();
    var label = model.colorsSummaryLabel();
    var expected = model.colorLabels[0] + ", " + model.colorLabels[1] + " +3";
    Test.assert(label.equals(expected));
    return true;
}

// --- Format sanity: label contains the first two color names ---

(:test)
function testColorsSummaryLabelContainsFirstName(logger as Test.Logger) as Boolean {
    _setLabelColorProps(true, true, true, false, false);
    var model = new SettingsModel();
    var label = model.colorsSummaryLabel();
    // Label must start with the white color name
    Test.assert(label.find(model.colorLabels[0]) != null);
    return true;
}

(:test)
function testColorsSummaryLabelContainsSecondName(logger as Test.Logger) as Boolean {
    _setLabelColorProps(true, true, true, false, false);
    var model = new SettingsModel();
    var label = model.colorsSummaryLabel();
    // Label must include the green color name
    Test.assert(label.find(model.colorLabels[1]) != null);
    return true;
}

(:test)
function testColorsSummaryLabelOverflowSymbol(logger as Test.Logger) as Boolean {
    // When 3+ colors are selected the label must contain " +"
    _setLabelColorProps(true, true, true, false, false);
    var model = new SettingsModel();
    var label = model.colorsSummaryLabel();
    Test.assert(label.find(" +") != null);
    return true;
}
