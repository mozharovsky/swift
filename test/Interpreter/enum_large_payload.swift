// RUN: %target-run-simple-swift(-Xfrontend -disable-availability-checking) | %FileCheck %s
// RUN: %target-run-simple-swift(-O -Xfrontend -disable-availability-checking) | %FileCheck %s

// REQUIRES: executable_test

// UNSUPPORTED: back_deployment_runtime || use_os_stdlib

// Writes each case of an enum with a large payload over every other case. Then
// it reads the case with the code for this type and with unspecialized code,
// which calls the value witnesses.

typealias Large = InlineArray<4097, UInt8>
typealias Objects = InlineArray<4097, Object?>

final class Object {
  static var count = 0
  init() { Object.count += 1 }
  deinit { Object.count -= 1 }
}

enum Loaded {
  case ready(Large)
  case waiting
  case failed
}

enum Twice {
  case first(Large)
  case second(Objects)
  case waiting
  case failed
}

@_semantics("optimize.sil.specialize.generic.never")
@inline(never)
func isNone<T>(_ value: T?) -> Bool {
  switch value {
  case .none: return true
  case .some: return false
  }
}

@_semantics("optimize.sil.specialize.generic.never")
@inline(never)
func caseName<T>(_ value: T) -> String {
  Mirror(reflecting: value).children.first?.label ?? "\(value)"
}

@inline(never)
func write(_ new: Large?, _ value: inout Large?) { value = new }

@inline(never)
func clear(_ value: inout Large?) { value = nil }

@inline(never)
func makeLoaded(_ index: Int) -> Loaded {
  switch index {
  case 0: return .ready(Large(repeating: 0xff))
  case 1: return .waiting
  default: return .failed
  }
}

@inline(never)
func makeTwice(_ index: Int) -> Twice {
  switch index {
  case 0: return .first(Large(repeating: 0xff))
  case 1: return .second(Objects(repeating: Object()))
  case 2: return .waiting
  default: return .failed
  }
}

@inline(never)
func name(_ value: Loaded) -> String {
  switch value {
  case .ready(let large): return "ready \(large[4096])"
  case .waiting: return "waiting"
  case .failed: return "failed"
  }
}

@inline(never)
func name(_ value: Twice) -> String {
  switch value {
  case .first(let large): return "first \(large[4096])"
  case .second(let objects): return "second \(objects[4096] != nil)"
  case .waiting: return "waiting"
  case .failed: return "failed"
  }
}

func testOptional() {
  var value: Large? = Large(repeating: 0xff)
  print(isNone(value), value == nil)
  clear(&value)
  print(isNone(value), value == nil)
  write(Large(repeating: 1), &value)
  print(isNone(value), value == nil)
}

func testLoaded() {
  for old in 0..<3 {
    for new in 0..<3 {
      var value = makeLoaded(old)
      value = makeLoaded(new)
      print(old, new, name(value), caseName(value))
    }
  }
}

func testTwice() {
  for old in 0..<4 {
    for new in 0..<4 {
      var value = makeTwice(old)
      value = makeTwice(new)
      print(old, new, name(value), caseName(value))
    }
  }
}

// CHECK:      false false
// CHECK-NEXT: true true
// CHECK-NEXT: false false
testOptional()

// CHECK-NEXT: 0 0 ready 255 ready
// CHECK-NEXT: 0 1 waiting waiting
// CHECK-NEXT: 0 2 failed failed
// CHECK-NEXT: 1 0 ready 255 ready
// CHECK-NEXT: 1 1 waiting waiting
// CHECK-NEXT: 1 2 failed failed
// CHECK-NEXT: 2 0 ready 255 ready
// CHECK-NEXT: 2 1 waiting waiting
// CHECK-NEXT: 2 2 failed failed
testLoaded()

// CHECK-NEXT: 0 0 first 255 first
// CHECK-NEXT: 0 1 second true second
// CHECK-NEXT: 0 2 waiting waiting
// CHECK-NEXT: 0 3 failed failed
// CHECK-NEXT: 1 0 first 255 first
// CHECK-NEXT: 1 1 second true second
// CHECK-NEXT: 1 2 waiting waiting
// CHECK-NEXT: 1 3 failed failed
// CHECK-NEXT: 2 0 first 255 first
// CHECK-NEXT: 2 1 second true second
// CHECK-NEXT: 2 2 waiting waiting
// CHECK-NEXT: 2 3 failed failed
// CHECK-NEXT: 3 0 first 255 first
// CHECK-NEXT: 3 1 second true second
// CHECK-NEXT: 3 2 waiting waiting
// CHECK-NEXT: 3 3 failed failed
testTwice()

// CHECK-NEXT: objects 0
print("objects", Object.count)
