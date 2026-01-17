//
// Copyright (c) 2026 Nightwind
// Inspired by https://github.com/theos/orion/blob/master/Sources/Orion/Dynamic.swift
//

import Foundation

///
/// Allows us to allocate our own instances of private API classes without linking.
/// Example:
/// let size = CCUILayoutSize(width: 2, height: 1)
/// let instance = Dynamic("CCUIModuleSettings").alloc(interface: CCUIModuleSettings.self).initWith(portraitLayoutSize: ..., landscapeLayoutSize: ...)
///
struct Dynamic {
    private let className: String

    init(_ name: String) {
        self.className = name
    }

    func alloc<I>(interface: I.Type) -> I {
        guard let cls = objc_getClass(className) as? AnyClass else {
            fatalError("Could not find class named \(className)")
        }

		let allocSelector = sel_getUid("alloc")

        guard let allocMethod = class_getClassMethod(cls, allocSelector) else {
			fatalError("Could not find alloc method in \(className)")
		}

        let allocIMP = method_getImplementation(allocMethod)

        let alloc = unsafeBitCast(allocIMP, to: (@convention(c) (AnyClass, Selector) -> Unmanaged<AnyObject>).self)

        let instance = alloc(cls, allocSelector).takeRetainedValue()
        return unsafeBitCast(instance, to: interface)
    }
}
