//
//  castHouseWidget01LiveActivity.swift
//  castHouseWidget01
//
//  Created by 🍉 on 2025/9/3.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct castHouseWidget01Attributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct castHouseWidget01LiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: castHouseWidget01Attributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension castHouseWidget01Attributes {
    fileprivate static var preview: castHouseWidget01Attributes {
        castHouseWidget01Attributes(name: "World")
    }
}

extension castHouseWidget01Attributes.ContentState {
    fileprivate static var smiley: castHouseWidget01Attributes.ContentState {
        castHouseWidget01Attributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: castHouseWidget01Attributes.ContentState {
         castHouseWidget01Attributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: castHouseWidget01Attributes.preview) {
   castHouseWidget01LiveActivity()
} contentStates: {
    castHouseWidget01Attributes.ContentState.smiley
    castHouseWidget01Attributes.ContentState.starEyes
}
