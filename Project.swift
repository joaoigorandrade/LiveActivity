import ProjectDescription

let bundleId = "com.example.liveactivity"
let appGroup = "group.\(bundleId)"

let project = Project(
    name: "LiveActivityDemo",
    settings: .settings(base: ["DEVELOPMENT_TEAM": .string(Environment.teamId.getString(default: ""))]),
    targets: [
        .target(
            name: "LiveActivityDemo",
            destinations: .iOS,
            product: .app,
            bundleId: bundleId,
            deploymentTargets: .iOS("17.2"),
            infoPlist: .extendingDefault(with: [
                "UILaunchScreen": [:],
                "NSSupportsLiveActivities": true,
                "NSAppTransportSecurity": ["NSAllowsLocalNetworking": true],
                "BackendURL": .string(Environment.backendUrl.getString(default: "http://localhost:3000")),
                "AppGroupID": .string(appGroup),
            ]),
            sources: ["Targets/App/Sources/**", "Shared/Sources/**"],
            entitlements: .dictionary([
                "aps-environment": "development",
                "com.apple.security.application-groups": .array([.string(appGroup)]),
            ]),
            dependencies: [.target(name: "LiveActivityWidget")]
        ),
        .target(
            name: "LiveActivityWidget",
            destinations: .iOS,
            product: .appExtension,
            bundleId: "\(bundleId).widget",
            deploymentTargets: .iOS("17.2"),
            infoPlist: .extendingDefault(with: [
                "NSExtension": ["NSExtensionPointIdentifier": "com.apple.widgetkit-extension"],
                "AppGroupID": .string(appGroup),
            ]),
            sources: ["Targets/Widget/Sources/**", "Shared/Sources/**"],
            entitlements: .dictionary([
                "com.apple.security.application-groups": .array([.string(appGroup)]),
            ])
        ),
    ]
)
