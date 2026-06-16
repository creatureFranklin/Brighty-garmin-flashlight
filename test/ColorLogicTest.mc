import Toybox.Test;
import Toybox.Lang;
import Toybox.Graphics;

// =============================================================================
// ColorLogic.contrastColor
//
// Rules:
//   0xFFFFFF (white)      → COLOR_BLACK
//   0xCCCCCC (light gray) → COLOR_BLACK
//   0x999999 (mid gray)   → COLOR_WHITE
//   COLOR_RED             → COLOR_WHITE
//   COLOR_BLACK           → COLOR_WHITE
//   everything else       → COLOR_WHITE (default)
// =============================================================================

(:test)
function testContrastColorWhite(logger as Test.Logger) as Boolean {
    Test.assert(ColorLogic.contrastColor(0xffffff) == Graphics.COLOR_BLACK);
    return true;
}

(:test)
function testContrastColorLightGray(logger as Test.Logger) as Boolean {
    // 0xCCCCCC is the 75%-brightness gray shade — should use black text
    Test.assert(ColorLogic.contrastColor(0xcccccc) == Graphics.COLOR_BLACK);
    return true;
}

(:test)
function testContrastColorMidGray(logger as Test.Logger) as Boolean {
    // 0x999999 is the 60%-brightness gray shade — white text per design decision
    Test.assert(ColorLogic.contrastColor(0x999999) == Graphics.COLOR_WHITE);
    return true;
}

(:test)
function testContrastColorRed(logger as Test.Logger) as Boolean {
    Test.assert(ColorLogic.contrastColor(Graphics.COLOR_RED) == Graphics.COLOR_WHITE);
    return true;
}

(:test)
function testContrastColorBlack(logger as Test.Logger) as Boolean {
    Test.assert(ColorLogic.contrastColor(Graphics.COLOR_BLACK) == Graphics.COLOR_WHITE);
    return true;
}

(:test)
function testContrastColorGreenFallsToDefault(logger as Test.Logger) as Boolean {
    // Green is not explicitly handled — falls through to default white
    Test.assert(ColorLogic.contrastColor(Graphics.COLOR_GREEN) == Graphics.COLOR_WHITE);
    return true;
}

(:test)
function testContrastColorYellowFallsToDefault(logger as Test.Logger) as Boolean {
    Test.assert(ColorLogic.contrastColor(Graphics.COLOR_YELLOW) == Graphics.COLOR_WHITE);
    return true;
}

(:test)
function testContrastColorOrangeFallsToDefault(logger as Test.Logger) as Boolean {
    Test.assert(ColorLogic.contrastColor(Graphics.COLOR_ORANGE) == Graphics.COLOR_WHITE);
    return true;
}

// =============================================================================
// ColorLogic.buildPattern — default strobe
// =============================================================================

(:test)
function testBuildPatternDefaultHasTwoSteps(logger as Test.Logger) as Boolean {
    var pat = ColorLogic.buildPattern(:strobe);
    Test.assert(pat.size() == 2);
    return true;
}

(:test)
function testBuildPatternDefaultFirstStepOn(logger as Test.Logger) as Boolean {
    var pat = ColorLogic.buildPattern(:strobe);
    Test.assert(pat[0][0] == true);
    Test.assert(pat[0][1] == 1);
    return true;
}

(:test)
function testBuildPatternDefaultSecondStepOff(logger as Test.Logger) as Boolean {
    var pat = ColorLogic.buildPattern(:strobe);
    Test.assert(pat[1][0] == false);
    Test.assert(pat[1][1] == 1);
    return true;
}

// =============================================================================
// ColorLogic.buildPattern — SOS (:sos)
//
// ITU Morse SOS:  S = ...  O = ---  S = ...
//   dot  = 1 unit ON
//   dash = 3 units ON
//   inter-element gap   = 1 unit OFF
//   inter-letter gap    = 3 units OFF
//   inter-word gap      = 7 units OFF
//
// 18 steps total.
// Duration: S=8 + O=14 + S+gap=12 → 34 units × 250 ms = 8 500 ms per cycle.
// =============================================================================

(:test)
function testBuildPatternSosHas18Steps(logger as Test.Logger) as Boolean {
    var pat = ColorLogic.buildPattern(:sos);
    Test.assert(pat.size() == 18);
    return true;
}

(:test)
function testBuildPatternSosStartsWithDotOn(logger as Test.Logger) as Boolean {
    var pat = ColorLogic.buildPattern(:sos);
    // Step 0: first S dot — ON for 1 unit
    Test.assert(pat[0][0] == true);
    Test.assert(pat[0][1] == 1);
    return true;
}

(:test)
function testBuildPatternSosInterElementGap(logger as Test.Logger) as Boolean {
    var pat = ColorLogic.buildPattern(:sos);
    // Step 1: gap between S dots — OFF for 1 unit
    Test.assert(pat[1][0] == false);
    Test.assert(pat[1][1] == 1);
    return true;
}

(:test)
function testBuildPatternSosSDotsAreOneUnit(logger as Test.Logger) as Boolean {
    var pat = ColorLogic.buildPattern(:sos);
    // First S (steps 0,2,4): each ON step must be 1 unit
    Test.assert(pat[0][0] == true);  Test.assert(pat[0][1] == 1);
    Test.assert(pat[2][0] == true);  Test.assert(pat[2][1] == 1);
    Test.assert(pat[4][0] == true);  Test.assert(pat[4][1] == 1);
    return true;
}

(:test)
function testBuildPatternSosInterLetterGapAfterS(logger as Test.Logger) as Boolean {
    var pat = ColorLogic.buildPattern(:sos);
    // Step 5: inter-letter gap after first S — OFF for 3 units
    Test.assert(pat[5][0] == false);
    Test.assert(pat[5][1] == 3);
    return true;
}

(:test)
function testBuildPatternSosDashesAreThreeUnits(logger as Test.Logger) as Boolean {
    var pat = ColorLogic.buildPattern(:sos);
    // O (steps 6,8,10): each dash ON step must be 3 units
    Test.assert(pat[6][0] == true);   Test.assert(pat[6][1] == 3);
    Test.assert(pat[8][0] == true);   Test.assert(pat[8][1] == 3);
    Test.assert(pat[10][0] == true);  Test.assert(pat[10][1] == 3);
    return true;
}

(:test)
function testBuildPatternSosInterLetterGapAfterO(logger as Test.Logger) as Boolean {
    var pat = ColorLogic.buildPattern(:sos);
    // Step 11: inter-letter gap after O — OFF for 3 units
    Test.assert(pat[11][0] == false);
    Test.assert(pat[11][1] == 3);
    return true;
}

(:test)
function testBuildPatternSosSecondSDotsAreOneUnit(logger as Test.Logger) as Boolean {
    var pat = ColorLogic.buildPattern(:sos);
    // Second S (steps 12,14,16)
    Test.assert(pat[12][0] == true);  Test.assert(pat[12][1] == 1);
    Test.assert(pat[14][0] == true);  Test.assert(pat[14][1] == 1);
    Test.assert(pat[16][0] == true);  Test.assert(pat[16][1] == 1);
    return true;
}

(:test)
function testBuildPatternSosWordGapIsSevenUnits(logger as Test.Logger) as Boolean {
    var pat = ColorLogic.buildPattern(:sos);
    // Step 17 (last): word gap — OFF for 7 units
    Test.assert(pat[17][0] == false);
    Test.assert(pat[17][1] == 7);
    return true;
}

(:test)
function testBuildPatternSosTotalDurationIs34Units(logger as Test.Logger) as Boolean {
    // S=8 + O=14 + S+gap=12 = 34 units × 250 ms = 8 500 ms per cycle
    var pat = ColorLogic.buildPattern(:sos);
    var total = 0;
    for (var i = 0; i < pat.size(); i += 1) {
        total += pat[i][1];
    }
    Test.assert(total == 34);
    return true;
}

(:test)
function testBuildPatternSosAlternatesOnOff(logger as Test.Logger) as Boolean {
    // Each step must alternate between ON and OFF
    var pat = ColorLogic.buildPattern(:sos);
    for (var i = 1; i < pat.size(); i += 1) {
        Test.assert(pat[i][0] != pat[i - 1][0]);
    }
    return true;
}
