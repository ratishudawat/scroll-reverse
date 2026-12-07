// scroll-reverse: flips scroll direction for wheel mice only.
// The trackpad follows System Settings; the mouse always goes the opposite way.
// Build: swiftc -O main.swift -o scroll-reverse && codesign --force --options runtime -s - scroll-reverse

import ApplicationServices
import CoreGraphics
import Foundation

var tap: CFMachPort?

func handle(proxy: CGEventTapProxy, type: CGEventType, event: CGEvent,
            refcon: UnsafeMutableRawPointer?) -> Unmanaged<CGEvent>? {
    // macOS switches a tap off if it is slow or the user input is blocked; switch it back on.
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
        return Unmanaged.passUnretained(event)
    }

    // Trackpads (and Magic Mouse) send continuous scrolling. Wheel mice send steps.
    guard type == .scrollWheel,
          event.getIntegerValueField(.scrollWheelEventIsContinuous) == 0 else {
        return Unmanaged.passUnretained(event)
    }

    // Read every value first, then write them all back negated.
    let d1 = event.getIntegerValueField(.scrollWheelEventDeltaAxis1)
    let d2 = event.getIntegerValueField(.scrollWheelEventDeltaAxis2)
    let f1 = event.getDoubleValueField(.scrollWheelEventFixedPtDeltaAxis1)
    let f2 = event.getDoubleValueField(.scrollWheelEventFixedPtDeltaAxis2)
    let p1 = event.getIntegerValueField(.scrollWheelEventPointDeltaAxis1)
    let p2 = event.getIntegerValueField(.scrollWheelEventPointDeltaAxis2)

    event.setIntegerValueField(.scrollWheelEventDeltaAxis1, value: -d1)
    event.setIntegerValueField(.scrollWheelEventDeltaAxis2, value: -d2)
    event.setDoubleValueField(.scrollWheelEventFixedPtDeltaAxis1, value: -f1)
    event.setDoubleValueField(.scrollWheelEventFixedPtDeltaAxis2, value: -f2)
    event.setIntegerValueField(.scrollWheelEventPointDeltaAxis1, value: -p1)
    event.setIntegerValueField(.scrollWheelEventPointDeltaAxis2, value: -p2)

    return Unmanaged.passUnretained(event)
}

// Ask for Accessibility permission once, then wait until it is granted.
let prompt = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
if !AXIsProcessTrustedWithOptions(prompt) {
    print("Waiting for Accessibility permission...")
    while !AXIsProcessTrusted() { Thread.sleep(forTimeInterval: 2) }
}

let mask = CGEventMask(1 << CGEventType.scrollWheel.rawValue)
guard let newTap = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap,
                                     options: .defaultTap, eventsOfInterest: mask,
                                     callback: handle, userInfo: nil) else {
    print("Could not create event tap.")
    exit(1)
}
tap = newTap

let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, newTap, 0)
CFRunLoopAddSource(CFRunLoopGetCurrent(), source, .commonModes)
CGEvent.tapEnable(tap: newTap, enable: true)
print("scroll-reverse running.")
CFRunLoopRun()
