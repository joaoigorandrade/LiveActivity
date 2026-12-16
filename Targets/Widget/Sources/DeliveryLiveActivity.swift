import ActivityKit
import SwiftUI
import WidgetKit

@main
struct DeliveryLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: DeliveryAttributes.self) { context in
            HStack {
                URLImage(url: context.state.imageURL)
                    .frame(width: 64, height: 64)
                    .clipShape(.rect(cornerRadius: 12))
                VStack(alignment: .leading) {
                    Text(context.state.status).font(.headline)
                    ProgressView(value: context.state.progress)
                }
            }
            .padding()
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    URLImage(url: context.state.imageURL)
                        .frame(width: 52, height: 52)
                        .clipShape(.rect(cornerRadius: 12))
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(context.state.status).font(.headline)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ProgressView(value: context.state.progress)
                }
            } compactLeading: {
                URLImage(url: context.state.imageURL)
                    .frame(width: 22, height: 22)
                    .clipShape(.circle)
            } compactTrailing: {
                Text(context.state.progress, format: .percent)
            } minimal: {
                URLImage(url: context.state.imageURL).clipShape(.circle)
            }
        }
    }
}
