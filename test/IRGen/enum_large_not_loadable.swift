// RUN: %target-swift-frontend -target %target-swift-6.2-abi-triple -emit-irgen -Onone %s | %FileCheck %s
// RUN: %target-swift-frontend -target %target-swift-6.2-abi-triple -emit-irgen -O %s | %FileCheck %s

// An array with more than 4096 elements is not loadable. The code for an enum
// with such a payload must not grow with the size of the payload.

// REQUIRES: PTRSIZE=64

public typealias Large = InlineArray<4097, UInt8>

public enum Loaded {
  case ready(Large)
  case waiting
  case failed
}

public enum Twice {
  case first(Large)
  case second(Large)
  case waiting
  case failed
}

// The payload has 512 whole words and one byte.

// CHECK-LABEL: define {{.*}} @"$s23enum_large_not_loadable5clearyys11InlineArrayVy$4096_s5UInt8VGSgzF"(
// CHECK-NOT:     store i64
// CHECK:         call void @llvm.memset.p0.i64(ptr {{.*}}, i8 0, i64 4097, i1 false)
// CHECK-NOT:     store i64
// CHECK:         store i8 1
// CHECK:       }
public func clear(_ value: inout Large?) {
  value = nil
}

// The first word holds the index of the case.

// CHECK-LABEL: define {{.*}} @"$s23enum_large_not_loadable4failyyAA6LoadedOzF"(
// CHECK:         store i64 1
// CHECK-NOT:     store i64
// CHECK:         call void @llvm.memset.p0.i64(ptr {{.*}}, i8 0, i64 4089, i1 false)
// CHECK-NOT:     store i64
// CHECK:         store i8 1
// CHECK:       }
public func fail(_ value: inout Loaded) {
  value = .failed
}

// CHECK-LABEL: define {{.*}} @"$s23enum_large_not_loadable9isWaitingySbAA6LoadedOzF"(
// CHECK-NOT:     load i64
// CHECK:         call i32 @"$s23enum_large_not_loadable6LoadedOWOg"(
// CHECK-NOT:     load i64
// CHECK:       }
public func isWaiting(_ value: inout Loaded) -> Bool {
  if case .waiting = value { true } else { false }
}

// CHECK-LABEL: define {{.*}} @"$s23enum_large_not_loadable9isWaitingySbAA5TwiceOzF"(
// CHECK-NOT:     load i64
// CHECK:         call i32 @"$s23enum_large_not_loadable5TwiceOWOg"(
// CHECK-NOT:     load i64
// CHECK:       }
public func isWaiting(_ value: inout Twice) -> Bool {
  if case .waiting = value { true } else { false }
}
