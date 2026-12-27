import Foundation

public protocol DayViewStateUpdating: AnyObject {
    func move(from oldDateComponents: DateComponents, to newDateComponents: DateComponents)
}

public final class DayViewState {
    public private(set) var calendar: Calendar
    public private(set) var selectedDateComponents: DateComponents
    public var selectedDate: Date {
        selectedDateComponents.date(in: calendar)
    }
    private var clients = [DayViewStateUpdating]()

    public init(date: Date = Date(), calendar: Calendar = Calendar.autoupdatingCurrent) {
        self.calendar = calendar
        self.selectedDateComponents = date.dateOnlyComponents(calendar: calendar)
    }

    public func move(to date: Date) {
        move(to: date.dateOnlyComponents(calendar: calendar), notifying: clients)
    }

    public func move(to dateComponents: DateComponents) {
        guard let year = dateComponents.year, let month = dateComponents.month, let day = dateComponents.day else { return }
        let newDateComponents = DateComponents(year: year, month: month, day: day)
        guard newDateComponents.isValidDate(in: calendar) else { return }
        move(to: newDateComponents, notifying: clients)
    }

    public func client(client: DayViewStateUpdating, didMoveTo date: Date) {
        move(to: date.dateOnlyComponents(calendar: calendar), notifying: allClientsWithout(client: client))
    }

    public func subscribe(client: DayViewStateUpdating) {
        clients.append(client)
    }

    public func unsubscribe(client: DayViewStateUpdating) {
        clients = allClientsWithout(client: client)
    }

    private func allClientsWithout(client: DayViewStateUpdating) -> [DayViewStateUpdating] {
        clients.filter{$0 !== client}
    }

    private func move(to newDateComponents: DateComponents, notifying clients: [DayViewStateUpdating]) {
        let oldDateComponents = selectedDateComponents
        guard newDateComponents != oldDateComponents else { return }
        for client in clients {
            client.move(from: oldDateComponents, to: newDateComponents)
        }
        selectedDateComponents = newDateComponents
    }
}
