//
// Copyright (c) 2026 Nightwind
//

import UIKit
import CydiaSubstrate

private let kRTLDDefault = UnsafeMutableRawPointer(bitPattern: -2)

private let kCustomGestureName: String = "homebarsiri.homeGrabber.bounce.doubleTap"

// Getting the keyboard request source at runtime is more stable than hardcoding
@available(iOS 13.0, *)
private let keyboardRequestSource: Int? = {
    guard let sourceGetNameSymbol = dlsym(kRTLDDefault, "SASRequestSourceGetName") else { return nil }
    let SASRequestSourceGetName = unsafeBitCast(sourceGetNameSymbol, to: (@convention(c) (Int) -> CFString?).self)
    
    for i in 0..<200 {
        guard let name = SASRequestSourceGetName(i) as String? else {
            break
        }
        if name == "SASRequestSourceKeyboard" {
            return i
        }
    }

    return nil
}()

@available(iOS, deprecated: 14.0)
private var cachedTextInputEnabled: Bool = false

// Inspired by: https://github.com/DGh0st/DVirtualHome/blob/feacb38268e7b888b7c6867761c48b10e926f925/Tweak.xm#L183-L203
private func presentSiri() {
	if #available(iOS 14.0, *) {
		// Do nothing
	} else {
		guard let textUserDefaults = UserDefaults(suiteName: "com.apple.siri.textinput") else { return }
		cachedTextInputEnabled = textUserDefaults.bool(forKey: "SiriUITextInputEnabled")
		textUserDefaults.set(true, forKey: "SiriUITextInputEnabled")
	}

	guard let assistantControllerClass = objc_getClass("SBAssistantController") as? NSObject else { return }
	let assistantControllerMeta = unsafeBitCast(assistantControllerClass, to: SBAssistantControllerMeta.self)
	
	let assistantController = assistantControllerMeta.sharedInstance()

	if #available(iOS 13.0, *) {
		guard let keyboardRequestSource = keyboardRequestSource else { return }

		guard let presentation = Ivars.getIvar(target: assistantController, name: "_mainScreenSiriPresentation", type: SiriPresentationSpringBoardMainScreenViewController.self) else { return }

		let presentationOptions: SiriPresentationOptions = {
			let options = Dynamic("SiriPresentationOptions")
				.alloc(interface: SiriPresentationOptions.self)

			if #available(iOS 16.0, *) {
				return options.initWith(
					wakeScreen: true,
					hideOtherWindowsDuringAppearance: false,
					rotationStyle: 2,
					requestSource: keyboardRequestSource
				)
			} else {
				let initialized = options.`init`()
				initialized.wakeScreen = true
				initialized.hideOtherWindowsDuringAppearance = false
				
				if #available(iOS 14.0, *) {
					initialized.rotationStyle = 2
				}

				return initialized
			}
		}()

		let uiPresentationIdentifier: String
		
		if #available(iOS 14.0, *) {
			uiPresentationIdentifier = "com.apple.siri.Compact"
		} else {
			uiPresentationIdentifier = "com.apple.siri.Siriland"
		}

		let requestOptions = Dynamic("SASRequestOptions")
			.alloc(interface: SASRequestOptions.self)
			.initWith(requestSource: keyboardRequestSource, uiPresentationIdentifier: uiPresentationIdentifier)

		requestOptions.useAutomaticEndpointing = true
		
		let applicationInfo = Dynamic("AFApplicationInfo")
			.alloc(interface: AFApplicationInfo.self)
			.initWith(coder: nil)

		applicationInfo.pid = ProcessInfo.processInfo.processIdentifier
		if let bundleIdentifier = Bundle.main.bundleIdentifier {
			applicationInfo.identifier = bundleIdentifier
		}

		requestOptions.contextAppInfosForSiriViewController = [applicationInfo]
		
		// Set requestSource via ivar to avoid setter explicit guard behavior
		Ivars.setIvar(target: requestOptions, name: "_requestSource", value: keyboardRequestSource)
		
		presentation._presentSiriViewController(presentationOptions: presentationOptions, requestOptions: requestOptions)
	} else {
		assistantController.handleSiriButtonDownEventFromSource(1, activationEvent: 1)
		assistantController.handleSiriButtonUpEventFromSource(1)
	}
}

private enum SBHomeGrabberRevealGesturesManagerHook {
	private static let targetClass: AnyClass? = objc_getClass("SBHomeGrabberRevealGesturesManager") as? AnyClass

	private static var origIMP: IMP?

	static func hook() {
		guard let targetClass = targetClass else { return }

		typealias HookType = @convention(c) (SBHomeGrabberRevealGesturesManager, Selector) -> SBHomeGrabberRevealGesturesManager
		let hook: HookType = { target, selector in
			let orig = unsafeBitCast(Self.origIMP, to: HookType.self)

			let recognizer = UITapGestureRecognizer(target: target, action: #selector(SBHomeGrabberRevealGesturesManager._hbs_bounceDoubleTapRecognized(_:)))
			recognizer.name = kCustomGestureName
			recognizer.numberOfTapsRequired = 2
			recognizer.cancelsTouchesInView = false
			recognizer.delaysTouchesBegan = false
			recognizer.delaysTouchesEnded = false
			recognizer.delegate = target

			let origInit = orig(target, selector)

			guard let systemGestureManagerClass = objc_getClass("SBSystemGestureManager") as? NSObject else { return origInit }

			let systemGestureManagerMeta = unsafeBitCast(systemGestureManagerClass, to: SBSystemGestureManagerMeta.self)
			let displayManager = systemGestureManagerMeta.mainDisplayManager()

			displayManager.addGestureRecognizer(recognizer, withType: 1337)

			return origInit
		}

		MSHookMessageEx(targetClass, #selector(SBHomeGrabberRevealGesturesManager.`init`), unsafeBitCast(hook, to: IMP.self), &origIMP)
	}

	static func addGestureRecognizerTarget() {
		guard let targetClass = targetClass else { return }

		let implementation: @convention(c) (SBHomeGrabberRevealGesturesManager, Selector, UITapGestureRecognizer) -> Void = { target, selector, sender in
			guard let registeredGrabbersHashTable = Ivars.getIvar(target: target, name: "_registeredGrabbers", type: NSHashTable<UIView>.self) else { return }
			
			for registeredGrabber in registeredGrabbersHashTable.allObjects {
				guard let pillView = Ivars.getIvar(target: registeredGrabber, name: "_pillView", type: UIView.self) else { continue }
				guard !pillView.frame.isEmpty else { continue }

				let expandedFrame = pillView.frame.insetBy(dx: -50, dy: -50)
				if expandedFrame.contains(sender.location(in: registeredGrabber)) {
					presentSiri()
					break
				}
			}
		}

		class_addMethod(targetClass, #selector(SBHomeGrabberRevealGesturesManager._hbs_bounceDoubleTapRecognized(_:)), unsafeBitCast(implementation, to: IMP.self), "v@:@")
	}
}

@available(iOS, introduced: 13.0, deprecated: 14.0)
private enum SiriPresentationSpringBoardMainScreenViewControllerHook {
	private static var origIMP: IMP?

	static func hook() {
		guard let targetClass = objc_getClass("SiriPresentationSpringBoardMainScreenViewController") as? AnyClass else { return }

		typealias HookType = @convention(c) (SiriPresentationSpringBoardMainScreenViewController, Selector, AnyObject) -> Void
		let hook: HookType = { target, selector, completion in
			let orig = unsafeBitCast(Self.origIMP, to: HookType.self)
			orig(target, selector, completion)
			
			if #available(iOS 14.0, *) {
				// Do nothing
			} else {
				guard let textUserDefaults = UserDefaults(suiteName: "com.apple.siri.textinput") else { return }
				textUserDefaults.set(cachedTextInputEnabled, forKey: "SiriUITextInputEnabled")
			}
		}

		MSHookMessageEx(targetClass, #selector(SiriPresentationSpringBoardMainScreenViewController._wasDismissed(completion:)), unsafeBitCast(hook, to: IMP.self), &origIMP)
	}
}

@available(iOS, deprecated: 13.0)
private enum SBSystemGestureManagerHook {
	private static var origIMP: IMP?

	static func hook() {
		guard let targetClass = objc_getClass("SBSystemGestureManager") as? AnyClass else { return }

		typealias HookType = @convention(c) (SBSystemGestureManager, Selector, UIGestureRecognizer) -> Void
		let hook: HookType = { target, selector, gestureRecognizer in
			// Avoids a crash with analytics on iOS 11 and 12
			if gestureRecognizer.name != kCustomGestureName {
				let orig = unsafeBitCast(Self.origIMP, to: HookType.self)
				orig(target, selector, gestureRecognizer)
			}
		}

		MSHookMessageEx(targetClass, #selector(SBSystemGestureManager._systemGestureChanged(_:)), unsafeBitCast(hook, to: IMP.self), &origIMP)
	}
}

@available(iOS, deprecated: 13.0)
private enum SBAssistantRootViewControllerHook {
	private static var origIMP: IMP?

	static func hook() {
		guard let targetClass = objc_getClass("SBAssistantRootViewController") as? AnyClass else { return }

		typealias HookType = @convention(c) (SBAssistantRootViewController, Selector, Bool) -> Void
		let hook: HookType = { target, selector, animated in
			let orig = unsafeBitCast(Self.origIMP, to: HookType.self)
			orig(target, selector, animated)

			guard let textUserDefaults = UserDefaults(suiteName: "com.apple.siri.textinput") else { return }
			textUserDefaults.set(cachedTextInputEnabled, forKey: "SiriUITextInputEnabled")
		}

		MSHookMessageEx(targetClass, #selector(SBAssistantRootViewController.viewDidDisappear(_:)), unsafeBitCast(hook, to: IMP.self), &origIMP)
	}
}

@_cdecl("swift_init")
func tweakInit() {
	SBHomeGrabberRevealGesturesManagerHook.addGestureRecognizerTarget()
	SBHomeGrabberRevealGesturesManagerHook.hook()

	if #available(iOS 14.0, *) {
		// Do nothing
	} else if #available(iOS 13.0, *) {
		SiriPresentationSpringBoardMainScreenViewControllerHook.hook()
	} else {
		SBSystemGestureManagerHook.hook()
		SBAssistantRootViewControllerHook.hook()
	}
}
