// RUN: %target-run-simple-swift(-I %S/Inputs/ -Xfrontend -cxx-interoperability-mode=default -Onone)
// RUN: %target-run-simple-swift(-I %S/Inputs/ -Xfrontend -cxx-interoperability-mode=default -O)
//
// REQUIRES: executable_test

// On x86_64, C++ returns no register for the start of this class, because the
// start has only an empty member.

import ReturnsPaddedClass
import StdlibUnittest

var suite = TestSuite("Padded classes that functions return")

suite.test("An empty member at the start") {
  let value = makeStartsWithEmpty()
  expectEqual(1, value.x)
  expectEqual(2, value.y)
  expectTrue(callStartsWithEmpty {
    var value = StartsWithEmpty()
    value.x = 1
    value.y = 2
    return value
  })
}

runAllTests()
