import ActivityKit
import SwiftUI

@main
struct LiveActivityDemoApp: App {
    @UIApplicationDelegateAdaptor private var delegate: AppDelegate

    var body: some Scene {
        WindowGroup {
            Button("Start Live Activity") {
                let state = DeliveryAttributes.ContentState(
                    status: "Preparing", progress: 0.1, imageURL: "https://picsum.photos/id/1080/200/200")
                _ = try? Activity.request(
                    attributes: DeliveryAttributes(orderId: "local"),
                    content: .init(state: state, staleDate: nil),
                    pushType: .token)
            }
        }
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        Task {
            for await token in Activity<DeliveryAttributes>.pushToStartTokenUpdates {
                await post("push-to-start", ["token": hex(token)])
            }
        }
        Task {
            for await activity in Activity<DeliveryAttributes>.activityUpdates {
                observe(activity)
            }
        }
        Activity<DeliveryAttributes>.activities.forEach(observe)
        return true
    }

    func observe(_ activity: Activity<DeliveryAttributes>) {
        Task {
            for await token in activity.pushTokenUpdates {
                await post("activity", ["orderId": activity.attributes.orderId, "token": hex(token)])
            }
        }
        Task {
            if await URLImage.download(activity.content.state.imageURL) {
                await activity.update(activity.content)
            }
            for await content in activity.contentUpdates {
                if await URLImage.download(content.state.imageURL) {
                    await activity.update(content)
                }
            }
        }
    }

    func post(_ path: String, _ body: [String: String]) async {
        let backend = Bundle.main.object(forInfoDictionaryKey: "BackendURL") as! String
        var request = URLRequest(url: URL(string: "\(backend)/register/\(path)")!)
        request.httpMethod = "POST"
        request.httpBody = try? JSONEncoder().encode(body)
        _ = try? await URLSession.shared.data(for: request)
    }

    func hex(_ data: Data) -> String {
        data.map { String(format: "%02x", $0) }.joined()
    }
}
