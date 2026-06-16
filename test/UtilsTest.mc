import Toybox.Test;
import Toybox.Lang;

// =============================================================================
// Utils.min
// =============================================================================

(:test)
function testMinReturnsFirstWhenSmaller(logger as Test.Logger) as Boolean {
    Test.assert(Utils.min(3, 5) == 3);
    return true;
}

(:test)
function testMinReturnsSecondWhenSmaller(logger as Test.Logger) as Boolean {
    Test.assert(Utils.min(5, 3) == 3);
    return true;
}

(:test)
function testMinReturnsValueWhenEqual(logger as Test.Logger) as Boolean {
    Test.assert(Utils.min(4, 4) == 4);
    return true;
}

(:test)
function testMinNegativeNumbers(logger as Test.Logger) as Boolean {
    Test.assert(Utils.min(-10, -3) == -10);
    return true;
}

(:test)
function testMinNegativeAndPositive(logger as Test.Logger) as Boolean {
    Test.assert(Utils.min(-1, 1) == -1);
    return true;
}

(:test)
function testMinZeroAndPositive(logger as Test.Logger) as Boolean {
    Test.assert(Utils.min(0, 7) == 0);
    return true;
}

// =============================================================================
// Utils.containsArray
// =============================================================================

(:test)
function testContainsArrayFindsValue(logger as Test.Logger) as Boolean {
    Test.assert(Utils.containsArray([10, 20, 30], 20) == true);
    return true;
}

(:test)
function testContainsArrayFindsFirst(logger as Test.Logger) as Boolean {
    Test.assert(Utils.containsArray([10, 20, 30], 10) == true);
    return true;
}

(:test)
function testContainsArrayFindsLast(logger as Test.Logger) as Boolean {
    Test.assert(Utils.containsArray([10, 20, 30], 30) == true);
    return true;
}

(:test)
function testContainsArrayReturnsFalseWhenMissing(logger as Test.Logger) as Boolean {
    Test.assert(Utils.containsArray([10, 20, 30], 99) == false);
    return true;
}

(:test)
function testContainsArrayReturnsFalseForNull(logger as Test.Logger) as Boolean {
    Test.assert(Utils.containsArray(null, 1) == false);
    return true;
}

(:test)
function testContainsArrayReturnsFalseForEmpty(logger as Test.Logger) as Boolean {
    Test.assert(Utils.containsArray([], 1) == false);
    return true;
}

// =============================================================================
// Utils.indexOfArray
// =============================================================================

(:test)
function testIndexOfReturnsCorrectIndex(logger as Test.Logger) as Boolean {
    Test.assert(Utils.indexOfArray([10, 20, 30], 20) == 1);
    return true;
}

(:test)
function testIndexOfReturnsZeroForFirstElement(logger as Test.Logger) as Boolean {
    Test.assert(Utils.indexOfArray([7, 8, 9], 7) == 0);
    return true;
}

(:test)
function testIndexOfReturnsLastIndex(logger as Test.Logger) as Boolean {
    Test.assert(Utils.indexOfArray([1, 2, 3], 3) == 2);
    return true;
}

(:test)
function testIndexOfReturnsMinus1WhenMissing(logger as Test.Logger) as Boolean {
    Test.assert(Utils.indexOfArray([1, 2, 3], 99) == -1);
    return true;
}

(:test)
function testIndexOfReturnsMinus1ForNull(logger as Test.Logger) as Boolean {
    Test.assert(Utils.indexOfArray(null, 5) == -1);
    return true;
}

(:test)
function testIndexOfReturnsMinus1ForEmpty(logger as Test.Logger) as Boolean {
    Test.assert(Utils.indexOfArray([], 1) == -1);
    return true;
}

// =============================================================================
// Utils.joinArray
// =============================================================================

(:test)
function testJoinArrayEmpty(logger as Test.Logger) as Boolean {
    Test.assert(Utils.joinArray([], ", ").equals(""));
    return true;
}

(:test)
function testJoinArrayNull(logger as Test.Logger) as Boolean {
    Test.assert(Utils.joinArray(null, ", ").equals(""));
    return true;
}

(:test)
function testJoinArraySingleElement(logger as Test.Logger) as Boolean {
    Test.assert(Utils.joinArray(["hello"], ", ").equals("hello"));
    return true;
}

(:test)
function testJoinArrayTwoElements(logger as Test.Logger) as Boolean {
    Test.assert(Utils.joinArray(["a", "b"], "-").equals("a-b"));
    return true;
}

(:test)
function testJoinArrayThreeElements(logger as Test.Logger) as Boolean {
    Test.assert(Utils.joinArray(["x", "y", "z"], ", ").equals("x, y, z"));
    return true;
}

(:test)
function testJoinArrayEmptySeparator(logger as Test.Logger) as Boolean {
    Test.assert(Utils.joinArray(["foo", "bar"], "").equals("foobar"));
    return true;
}

// =============================================================================
// Utils.concatenateArray
// =============================================================================

(:test)
function testConcatenateArrayNull(logger as Test.Logger) as Boolean {
    Test.assert(Utils.concatenateArray(null).size() == 0);
    return true;
}

(:test)
function testConcatenateArrayEmpty(logger as Test.Logger) as Boolean {
    Test.assert(Utils.concatenateArray([]).size() == 0);
    return true;
}

(:test)
function testConcatenateArraySingle(logger as Test.Logger) as Boolean {
    var result = Utils.concatenateArray([[1, 2, 3]]);
    Test.assert(result.size() == 3);
    Test.assert(result[0] == 1);
    Test.assert(result[1] == 2);
    Test.assert(result[2] == 3);
    return true;
}

(:test)
function testConcatenateArrayTwo(logger as Test.Logger) as Boolean {
    var result = Utils.concatenateArray([[1, 2], [3, 4]]);
    Test.assert(result.size() == 4);
    Test.assert(result[0] == 1);
    Test.assert(result[3] == 4);
    return true;
}

(:test)
function testConcatenateArrayThree(logger as Test.Logger) as Boolean {
    var result = Utils.concatenateArray([[1, 2], [3, 4], [5]]);
    Test.assert(result.size() == 5);
    Test.assert(result[4] == 5);
    return true;
}

(:test)
function testConcatenateArraySkipsNullInner(logger as Test.Logger) as Boolean {
    var result = Utils.concatenateArray([[1, 2], null, [3]]);
    Test.assert(result.size() == 3);
    Test.assert(result[0] == 1);
    Test.assert(result[2] == 3);
    return true;
}

(:test)
function testConcatenateArrayPreservesOrder(logger as Test.Logger) as Boolean {
    var result = Utils.concatenateArray([[10], [20], [30]]);
    Test.assert(result[0] == 10);
    Test.assert(result[1] == 20);
    Test.assert(result[2] == 30);
    return true;
}
