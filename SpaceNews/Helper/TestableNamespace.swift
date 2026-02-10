//
//  TestableNamespace.swift
//  SpaceNews
//
//  Created by Luis Barrios on 7/2/26.
//

#if DEBUG

import Foundation
import UIKit

final class TestableNamespace<Base> {
    let base: Base

    init(_ base: Base) {
        self.base = base
    }
}

protocol TestableNamespaceConvertible {}

extension TestableNamespaceConvertible {
    static var testable: TestableNamespace<Self>.Type {
        TestableNamespace<Self>.self
    }

    var testable: TestableNamespace<Self> {
        TestableNamespace(self)
    }
}

extension NSObject: TestableNamespaceConvertible {}

#endif
