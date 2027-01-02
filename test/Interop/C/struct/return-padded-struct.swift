// RUN: %target-run-simple-swift(-I %S/Inputs/ -Onone)
// RUN: %target-run-simple-swift(-I %S/Inputs/ -O)
//
// REQUIRES: executable_test

// C can return a small struct in registers. The fields must keep their offsets
// when Swift calls such a function, and when C calls a Swift function.

import ReturnPaddedStruct
import StdlibUnittest

var suite = TestSuite("Padded structs that functions return")

suite.test("Padding at the end of a nested struct") {
  let value = makeNested()
  expectEqual(1, value.inner.a)
  expectEqual(2, value.inner.b)
  expectEqual(3, value.c)
  expectTrue(isNested(value))
  expectTrue(callNested { Nested(inner: Inner(a: 1, b: 2), c: 3) })
}

suite.test("Padding before an aligned field") {
  let value = makeAligned()
  expectEqual(1, value.a)
  expectEqual(2, value.b)
  expectTrue(isAligned(value))
  expectTrue(callAligned { Aligned(a: 1, b: 2) })
}

suite.test("No padding in a packed struct") {
  let value = makePacked()
  expectEqual(1, value.a)
  expectEqual(2, value.b)
  expectTrue(isPacked(value))
  expectTrue(callPacked { Packed(a: 1, b: 2) })
}

suite.test("A larger alignment than the registers need") {
  var value = makeWide()
  expectTrue(isWide(value))
  value.a = 5
  expectEqual(5, value.a)
  expectEqual(4, value.d)
  expectTrue(callWide { Wide(a: 1, b: 2, c: 3, d: 4) })
}

suite.test("Only padding in the first register") {
  let value = makeLate()
  expectEqual(1, value.a)
  expectEqual(2, value.b)
  expectTrue(callLate {
    var value = Late()
    value.a = 1
    value.b = 2
    return value
  })
}

#if arch(arm64)
suite.test("Padding at the end of a vector") {
  if #available(SwiftStdlib 5.3, *) {
    let value = makeVectors()
    expectEqual(SIMD3(1, 2, 3), value.a)
    expectEqual(SIMD3(4, 5, 6), value.b)
    expectTrue(isVectors(value))
    expectTrue(callVectors { Vectors(a: SIMD3(1, 2, 3), b: SIMD3(4, 5, 6)) })
  }
}
#endif

runAllTests()
