// swiftc Sources/Extensions/Date+DateOnly.swift Sources/DayViewState.swift Tests/DayViewStateTests.swift -o DayViewStateTests && ./DayViewStateTests
import Foundation

private final class Observer: DayViewStateUpdating {
    var moves: [(from: DateComponents, to: DateComponents)] = []

    func move(from oldDateComponents: DateComponents, to newDateComponents: DateComponents) {
        moves.append((oldDateComponents, newDateComponents))
    }
}

@main
struct DayViewStateTests {
    static func main() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Los_Angeles")!
        let sunday = DateComponents(year: 2024, month: 3, day: 10)
        let monday = DateComponents(year: 2024, month: 3, day: 11)
        let evening = calendar.date(from: DateComponents(year: 2024, month: 3, day: 10, hour: 23))!
        let state = DayViewState(date: evening, calendar: calendar)
        let header = Observer()
        let timeline = Observer()
        state.subscribe(client: header)
        state.subscribe(client: timeline)

        let midnight = calendar.date(from: sunday)!
        precondition(state.selectedDateComponents == sunday && state.selectedDate == midnight)
        state.move(to: midnight)
        state.client(client: header, didMoveTo: evening)
        precondition(header.moves.isEmpty && timeline.moves.isEmpty)

        let nextDay = calendar.date(from: monday)!
        state.client(client: header, didMoveTo: nextDay)
        precondition(header.moves.isEmpty && timeline.moves.count == 1)
        precondition(timeline.moves[0].from == sunday && timeline.moves[0].to == monday)
        precondition(state.selectedDate.timeIntervalSince(midnight) == 23 * 3600)

        state.client(client: timeline, didMoveTo: evening)
        precondition(header.moves.count == 1 && timeline.moves.count == 1)
        precondition(header.moves[0].from == monday && header.moves[0].to == sunday)

        var components = monday
        components.timeZone = TimeZone(secondsFromGMT: 0)
        components.hour = 1
        state.move(to: components)
        state.move(to: nextDay)
        precondition(state.selectedDateComponents == monday && state.selectedDate == nextDay)
        precondition(header.moves.count == 2 && timeline.moves.count == 2)
        precondition(header.moves[1].to == monday && timeline.moves[1].to == monday)
    }
}
