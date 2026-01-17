//
// Copyright (c) 2026 Nightwind
//

import UIKit

@available(iOS 11.0, *)
@objc
protocol SBHomeGrabberRevealGesturesManager: UIGestureRecognizerDelegate {
	@objc func `init`() -> SBHomeGrabberRevealGesturesManager

	@objc func _hbs_bounceDoubleTapRecognized(_ sender: UITapGestureRecognizer)
}

@available(iOS 9.0, *)
@objc
protocol SBSystemGestureManager {
	@objc func addGestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, withType: UInt)
	@objc func _systemGestureChanged(_ gestureRecognizer: UIGestureRecognizer)
}

@available(iOS 9.0, *)
@objc
protocol SBSystemGestureManagerMeta {
	@objc func mainDisplayManager() -> SBSystemGestureManager
}

@available(iOS 8.0, *)
@objc
protocol AFApplicationInfo {
	@objc var identifier: String { get set }
	@objc var pid: Int32 { get set }

	@objc func initWith(coder: NSCoder?) -> AFApplicationInfo
}

@available(iOS 13.0, *)
@objc
protocol SiriPresentationOptions {
	@objc var wakeScreen: Bool { 
		get
		@available(iOS, deprecated: 16.0) set
	}

	@objc var hideOtherWindowsDuringAppearance: Bool { 
		get
		@available(iOS, deprecated: 16.0) set
	}

	@available(iOS 14.0, *)
	@objc var rotationStyle: NSInteger { 
		get
		@available(iOS, deprecated: 16.0) set
	}

	@available(iOS 16.0, *)
	@objc var requestSource: NSInteger { get }

	@available(iOS 16.0, *)
	@objc func initWith(wakeScreen: Bool, hideOtherWindowsDuringAppearance: Bool, rotationStyle: NSInteger, requestSource: NSInteger) -> SiriPresentationOptions

	@available(iOS, deprecated: 16.0, message: "Use initWith(wakeScreen:hideOtherWindowsDuringAppearance:rotationStyle:requestSource:) instead")
	@objc func `init`() -> SiriPresentationOptions
}

@available(iOS 13.0, *)
@objc
protocol SASRequestOptions {
	@objc var useAutomaticEndpointing: Bool { get set }
	@objc var contextAppInfosForSiriViewController: [AFApplicationInfo] { get set }

	@objc func initWith(requestSource: NSInteger, uiPresentationIdentifier: String) -> SASRequestOptions
}

@available(iOS 13.0, *)
@objc
protocol SiriPresentationSpringBoardMainScreenViewController {
	@objc func _presentSiriViewController(presentationOptions: SiriPresentationOptions, requestOptions: SASRequestOptions)
	@objc func _wasDismissed(completion: AnyObject)
}

@available(iOS 5.0, *)
@objc
protocol SBAssistantController {
	@discardableResult
	@available(iOS, introduced: 7.0, deprecated: 13.0)
	@objc func handleSiriButtonDownEventFromSource(_ source: Int, activationEvent: Int) -> Bool

	@available(iOS, introduced: 7.0, deprecated: 13.0)
	@objc func handleSiriButtonUpEventFromSource(_ source: Int)
}

@available(iOS 5.0, *)
@objc
protocol SBAssistantControllerMeta {
	@objc func sharedInstance() -> SBAssistantController
}

@available(iOS 5.0, *)
@objc
protocol SBAssistantRootViewController {
	@objc func viewDidDisappear(_ animated: Bool)
}
