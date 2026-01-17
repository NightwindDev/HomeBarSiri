//
// Copyright (c) 2026 Nightwind
//

import Foundation
import CydiaSubstrate

private let kRTLDDefault = UnsafeMutableRawPointer(bitPattern: -2)

private enum SiriUIIsTextInputEnabledHook {
	static func hook() {
		guard let symbol = dlsym(kRTLDDefault, "SiriUIIsTextInputEnabled") else { return }
		
		typealias HookType = @convention(c) () -> Bool
		let hook: HookType = {
			return true
		}

		MSHookFunction(symbol, unsafeBitCast(hook, to: UnsafeMutableRawPointer.self), nil)
	}
}

@_cdecl("swift_init")
func tweakInit() {
	SiriUIIsTextInputEnabledHook.hook()
}
