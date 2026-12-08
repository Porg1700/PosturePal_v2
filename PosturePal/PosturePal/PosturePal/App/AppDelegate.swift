import UIKit
import BackgroundTasks

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        // Register background task for motion monitoring
        BGTaskScheduler.shared.register(forTaskWithIdentifier: "com.posturepal.motion-update", using: nil) { task in
            self.handleMotionUpdate(task: task as! BGAppRefreshTask)
        }
        return true
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        scheduleBackgroundTask()
    }

    func applicationWillEnterForeground(_ application: UIApplication) {
        // Cancel background task when app comes to foreground
        BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: "com.posturepal.motion-update")
    }

    private func scheduleBackgroundTask() {
        let request = BGAppRefreshTaskRequest(identifier: "com.posturepal.motion-update")
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60) // 15 minutes

        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            print("Could not schedule background task: \(error)")
        }
    }

    private func handleMotionUpdate(task: BGAppRefreshTask) {
        scheduleBackgroundTask() // Schedule next one

        task.expirationHandler = {
            PostureManager.shared.stopMonitoring()
        }

        // PostureManager handles background monitoring via silent audio
        // This task mainly keeps the app alive for BGAppRefresh
        PostureManager.shared.refreshBackgroundMonitoring()

        task.setTaskCompleted(success: true)
    }
}