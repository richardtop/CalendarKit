import Foundation

public protocol DayViewStateUpdating: AnyObject {
    func move(from oldDate: DateComponents, to newDate: DateComponents)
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

    public func move(to components: DateComponents) {
        guard let year = components.year, let month = components.month, let day = components.day else { return }
        let date = DateComponents(year: year, month: month, day: day)
        guard date.isValidDate(in: calendar) else { return }
        move(to: date, notifying: clients)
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

    private func move(to date: DateComponents, notifying clients: [DayViewStateUpdating]) {
        let oldDate = selectedDateComponents
        guard date != oldDate else { return }
        for client in clients {
            client.move(from: oldDate, to: date)
        }
        selectedDateComponents = date
    }
}
