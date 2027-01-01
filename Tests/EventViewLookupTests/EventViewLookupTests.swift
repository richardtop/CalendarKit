import CalendarKit
import UIKit
import XCTest

private final class LookupDayViewController: DayViewController {
    var events: [EventDescriptor] = []

    override func eventsForDate(_ date: Date) -> [EventDescriptor] {
        events
    }
}

final class EventViewLookupTests: XCTestCase {
    @MainActor
    func testLookupUsesDescriptorIdentityAcrossReloads() throws {
        let controller = LookupDayViewController()
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        let start = controller.calendar.startOfDay(for: Date()).addingTimeInterval(12 * 3600)

        func makeEvent() -> Event {
            let event = Event()
            event.text = "Meeting"
            event.dateInterval = DateInterval(start: start, duration: 3600)
            return event
        }

        func assertView(for event: Event, line: UInt = #line) throws {
            let view = try XCTUnwrap(controller.eventViewFor(eventDescriptor: event), line: line)
            XCTAssertTrue(view.descriptor === event, line: line)
            XCTAssertTrue(view.window === window, line: line)
            XCTAssertFalse(view.bounds.isEmpty, line: line)
        }

        let first = makeEvent()
        let second = makeEvent()
        let allDay = makeEvent()
        allDay.isAllDay = true
        controller.events = [first, second, allDay]
        window.rootViewController = controller
        window.isHidden = false
        window.layoutIfNeeded()

        try assertView(for: first)
        try assertView(for: second)
        try assertView(for: allDay)
        let replacement = makeEvent()
        XCTAssertNil(controller.eventViewFor(eventDescriptor: replacement))

        controller.events = [replacement, second, allDay]
        controller.reloadData()
        XCTAssertNil(controller.eventViewFor(eventDescriptor: first))
        try assertView(for: replacement)
    }
}
