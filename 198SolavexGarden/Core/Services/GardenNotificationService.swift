import UserNotifications

enum GardenNotificationService {
    static let waterReminderID = "garden.water.reminder"

    static func requestAuthorization(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }

    static func scheduleDailyWaterReminder(hour: Int = 9, minute: Int = 0) {
        cancelAll()

        let content = UNMutableNotificationContent()
        content.title = "Time to Water Your Garden"
        content.body = "Check in on your habits to keep your plants healthy today."
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: waterReminderID, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    static func cancelAll() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [waterReminderID])
    }
}
