//
//  WatchlistViewModel.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import Foundation
import Observation
import UserNotifications

@Observable
class WatchlistViewModel {
    var menuItems: [MenuItem] = []

    func getData() async {
        guard menuItems.isEmpty else {
            return
        }
        let menuLoader = DiningMapViewModel()
        await menuLoader.getData()
        menuItems = menuLoader.menuItems
    }

    func occurrences(of dish: WatchedDish) -> [MenuItem] {
        var result: [MenuItem] = []
        for item in menuItems {
            if item.Recipe_Number == dish.recipeNumber, let day = item.serveDay, day < Week.end {
                let alreadyListed = result.contains { $0.Serve_Date == item.Serve_Date && $0.Location_Number == item.Location_Number && $0.meal == item.meal }
                if !alreadyListed {
                    result.append(item)
                }
            }
        }
        result.sort { ($0.serveDay ?? Date()) < ($1.serveDay ?? Date()) }
        return result
    }

    func daysText(for dish: WatchedDish) -> String {
        guard !menuItems.isEmpty else {
            return "Loading menu…"
        }
        let found = occurrences(of: dish)
        guard !found.isEmpty else {
            return "Not on the menu this week"
        }
        var days: [String] = []
        for item in found {
            let day = item.serveDay?.formatted(.dateTime.weekday(.abbreviated)) ?? item.Serve_Date
            if !days.contains(day) {
                days.append(day)
            }
        }
        return "\(found.count) \(found.count == 1 ? "time" : "times") this week: \(days.joined(separator: ", "))"
    }

    func sendTestAlert() async {
        let center = UNUserNotificationCenter.current()
        do {
            let allowed = try await center.requestAuthorization(options: [.alert, .sound])
            guard allowed else {
                print("😡 ERROR: Notifications are turned off for BCDineWise in Settings.")
                return
            }
            let content = UNMutableNotificationContent()
            content.title = "BC DineWise"
            content.body = "Alerts are working! 🦅"
            content.sound = .default
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
            let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
            try await center.add(request)
        } catch {
            print("😡 ERROR: Could not schedule the test alert. \(error.localizedDescription)")
        }
    }
}
