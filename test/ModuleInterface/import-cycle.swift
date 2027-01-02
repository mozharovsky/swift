/// An implicit build of module interfaces that import each other reports the
/// cycle. It must not wait for the lock that an enclosing build holds.

// RUN: %empty-directory(%t)
// RUN: split-file %s %t

// RUN: not %target-swift-frontend -typecheck %t/two.swift -I %t/Modules \
// RUN:   -module-cache-path %t/cache-two > %t/two.txt 2>&1
// RUN: %FileCheck %s --check-prefix=TWO --input-file=%t/two.txt

/// The modules that lead to the cycle are not a part of it.
// RUN: not %target-swift-frontend -typecheck %t/three.swift -I %t/Modules \
// RUN:   -module-cache-path %t/cache-three > %t/three.txt 2>&1
// RUN: %FileCheck %s --check-prefix=THREE --input-file=%t/three.txt

// TWO-NOT: error:
// TWO: Parts.swiftinterface:3:8: error: module dependency cycle: 'Kit.swiftinterface -> Parts.swiftinterface -> Kit.swiftinterface'
// TWO-NOT: no such module

// THREE-NOT: error:
// THREE: C.swiftinterface:3:8: error: module dependency cycle: 'A.swiftinterface -> B.swiftinterface -> C.swiftinterface -> A.swiftinterface'
// THREE-NOT: no such module

//--- two.swift
import Kit

//--- three.swift
import Entry

//--- Modules/Kit.swiftinterface
// swift-interface-format-version: 1.0
// swift-module-flags: -module-name Kit
import Parts

//--- Modules/Parts.swiftinterface
// swift-interface-format-version: 1.0
// swift-module-flags: -module-name Parts
import Kit

//--- Modules/Entry.swiftinterface
// swift-interface-format-version: 1.0
// swift-module-flags: -module-name Entry
import A

//--- Modules/A.swiftinterface
// swift-interface-format-version: 1.0
// swift-module-flags: -module-name A
import B

//--- Modules/B.swiftinterface
// swift-interface-format-version: 1.0
// swift-module-flags: -module-name B
import C

//--- Modules/C.swiftinterface
// swift-interface-format-version: 1.0
// swift-module-flags: -module-name C
import A
