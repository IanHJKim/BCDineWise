//
//  DiningMapViewModel.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import Foundation
import Observation
import UserNotifications
import CoreLocation

@Observable
class DiningMapViewModel {
    var menuItems: [MenuItem] = []
    var isLoading = false
    var urlString = "https://web.bc.edu/dining/menu/futureMenu_PROD.json"
    var todayURLString = "https://web.bc.edu/dining/menu/todayMenu_PROD.json"
    var userLocation: CLLocation?
    var hoursEntries: [HoursEntry] = []
    var hoursURLString = "https://web.bc.edu/dining/hours/diningHours.json"
    var savedMenuURL = URL.cachesDirectory.appending(path: "menu.json")

    var sortedHalls: [DiningHall] {
        var halls = DiningHall.all
        if let userLocation {
            halls = DiningHall.all.sorted { userLocation.distance(from: $0.location) < userLocation.distance(from: $1.location) }
        }
        let openHalls = halls.filter { status(for: $0).hasPrefix("Open") }
        let closedHalls = halls.filter { !status(for: $0).hasPrefix("Open") }
        return openHalls + closedHalls
    }

    func getData() async {
        guard !isLoading else {
            return
        }
        guard menuItems.isEmpty else {
            return
        }
        if loadSavedMenu() {
            return
        }
        isLoading = true
        print("🕸 Getting \(todayURLString) and \(urlString)")
        do {
            let todayItems = try await APIClient.fetch([MenuItem].self, from: todayURLString)
            let futureItems = try await APIClient.fetch([MenuItem].self, from: urlString)
            menuItems = todayItems + futureItems
            saveMenu()
        } catch {
            isLoading = false
            print("😡 ERROR: Could not get menus from \(todayURLString) or \(urlString). \(error.localizedDescription)")
        }
        isLoading = false
    }

    func loadSavedMenu() -> Bool {
        guard FileManager.default.fileExists(atPath: savedMenuURL.path()) else {
            return false
        }
        do {
            let data = try Data(contentsOf: savedMenuURL)
            let savedMenu = try JSONDecoder().decode(SavedMenu.self, from: data)
            let upcomingItems = savedMenu.items.filter { isTodayOrLater($0.Serve_Date) }
            guard savedMenu.downloadedOn >= Week.lastSunday, !upcomingItems.isEmpty else {
                print("📂 The saved menu is from before Sunday, so getting a new one")
                return false
            }
            menuItems = upcomingItems
            print("📂 Using the menu saved \(savedMenu.downloadedOn.formatted(date: .abbreviated, time: .shortened))")
            return true
        } catch {
            print("😡 ERROR: Could not read the saved menu at \(savedMenuURL.path()). \(error.localizedDescription)")
            return false
        }
    }

    func saveMenu() {
        do {
            let data = try JSONEncoder().encode(SavedMenu(items: menuItems))
            try data.write(to: savedMenuURL)
            print("💾 Saved \(menuItems.count) dishes on the phone")
        } catch {
            print("😡 ERROR: Could not save the menu to \(savedMenuURL.path()). \(error.localizedDescription)")
        }
    }

    func isTodayOrLater(_ serveDate: String) -> Bool {
        let parts = serveDate.split(separator: "/")
        guard parts.count == 3, let month = Int(parts[0]), let day = Int(parts[1]), let year = Int(parts[2]) else {
            print("😡 ERROR: Could not read the date \(serveDate)")
            return false
        }
        let now = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        let todayNumber = (now.year ?? 0) * 10000 + (now.month ?? 0) * 100 + (now.day ?? 0)
        return year * 10000 + month * 100 + day >= todayNumber
    }

    func trackLocation() async {
        do {
            for try await update in CLLocationUpdate.liveUpdates() {
                if update.authorizationDenied {
                    return
                }
                if let location = update.location {
                    userLocation = location
                }
            }
        } catch {
            print("😡 ERROR: Could not get your location. \(error.localizedDescription)")
        }
    }

    func distanceText(to hall: DiningHall) -> String {
        guard let userLocation else {
            return ""
        }
        let meters = userLocation.distance(from: hall.location)
        return Measurement(value: meters, unit: UnitLength.meters).formatted(.measurement(width: .abbreviated, usage: .road))
    }

    func items(for hall: DiningHall) -> [MenuItem] {
        return menuItems.filter { $0.Location_Number == hall.id }
    }

    func getHours() async {
        guard hoursEntries.isEmpty else {
            return
        }
        do {
            let page = try await APIClient.fetch(HoursPage.self, from: hoursURLString)
            hoursEntries = page.items
        } catch {
            print("😡 ERROR: Could not get hours from \(hoursURLString). \(error.localizedDescription)")
        }
    }

    func status(for hall: DiningHall) -> String {
        guard !hoursEntries.isEmpty else {
            return ""
        }
        let now = Calendar.current.dateComponents([.year, .month, .day, .weekday, .hour, .minute], from: Date())
        let todayNumber = (now.year ?? 0) * 10000 + (now.month ?? 0) * 100 + (now.day ?? 0)
        let weekday = String((now.weekday ?? 1) - 1)
        let minutesNow = (now.hour ?? 0) * 60 + (now.minute ?? 0)

        var meals = hoursEntries.filter { entry in
            let firstDay = Int(entry.dateBegin.split(separator: "-").joined(separator: "")) ?? 0
            let lastDay = Int(entry.dateEnd.split(separator: "-").joined(separator: "")) ?? 0
            var runsToday = true
            if let days = entry.days {
                runsToday = days.split(separator: ":").contains { $0 == weekday }
            }
            return entry.area == hall.hoursArea
                && firstDay <= todayNumber && todayNumber <= lastDay
                && runsToday
                && entry.timeBegin != entry.timeEnd
        }

        let oneDayChanges = meals.filter { $0.days == nil }
        if !oneDayChanges.isEmpty {
            meals = oneDayChanges
        }
        meals.sort { minutes(from: $0.timeBegin) < minutes(from: $1.timeBegin) }

        for meal in meals {
            if minutes(from: meal.timeBegin) <= minutesNow && minutesNow < minutes(from: meal.timeEnd) {
                return "Open · \(meal.session ?? "Meal") until \(timeText(fromMinutes: minutes(from: meal.timeEnd)))"
            }
        }
        for meal in meals {
            if minutesNow < minutes(from: meal.timeBegin) {
                return "Closed · \(meal.session ?? "Meal") at \(timeText(fromMinutes: minutes(from: meal.timeBegin)))"
            }
        }
        return "Closed for today"
    }

    func minutes(from time: String) -> Int {
        guard let number = Int(time) else {
            print("😡 ERROR: Could not read the time \(time)")
            return 0
        }
        return number / 100 * 60 + number % 100
    }

    func timeText(fromMinutes minutes: Int) -> String {
        let date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(Double(minutes * 60))
        return date.formatted(date: .omitted, time: .shortened)
    }

    func scheduleAlerts(for watchedDishes: [WatchedDish]) async {
        guard !menuItems.isEmpty else {
            return
        }
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        guard !watchedDishes.isEmpty else {
            return
        }
        do {
            let allowed = try await center.requestAuthorization(options: [.alert, .sound])
            guard allowed else {
                print("😡 ERROR: Notifications are turned off for BCDineWise in Settings.")
                return
            }
            var alertCount = 0
            for dish in watchedDishes {
                let matches = menuItems.filter { $0.Recipe_Number == dish.recipeNumber }

                var servedDates: [String] = []
                for item in matches {
                    if !servedDates.contains(item.Serve_Date) {
                        servedDates.append(item.Serve_Date)
                    }
                }

                for date in servedDates {
                    var locations: [String] = []
                    for item in matches {
                        let place = "\(item.Location_Name) - \(item.meal.rawValue)"
                        if item.Serve_Date == date && !locations.contains(place) {
                            locations.append(place)
                        }
                    }

                    let parts = date.split(separator: "/")
                    guard parts.count == 3, let month = Int(parts[0]), let day = Int(parts[1]), let year = Int(parts[2]) else {
                        print("😡 ERROR: Could not read the date \(date)")
                        continue
                    }
                    var when = DateComponents()
                    when.year = year
                    when.month = month
                    when.day = day
                    when.hour = 7

                    let content = UNMutableNotificationContent()
                    content.title = "\(dish.dishName) is on the menu!"
                    content.body = "\(date) at \(locations.joined(separator: ", "))"
                    content.sound = .default

                    let trigger = UNCalendarNotificationTrigger(dateMatching: when, repeats: false)
                    let request = UNNotificationRequest(identifier: "\(dish.recipeNumber)-\(date)", content: content, trigger: trigger)
                    try await center.add(request)
                    alertCount += 1
                }
            }
            print("🔔 Scheduled \(alertCount) meal alerts for \(watchedDishes.count) watched dishes")
        } catch {
            print("😡 ERROR: Could not schedule alerts. \(error.localizedDescription)")
        }
    }
}
