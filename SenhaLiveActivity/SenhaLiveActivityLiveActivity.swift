import ActivityKit
import WidgetKit
import SwiftUI

struct SenhaLiveActivityLiveActivity: Widget {
    
    var body: some WidgetConfiguration {
        
        ActivityConfiguration(for: SenhaActivityAttributes.self) { context in
            
            VStack(spacing: 8) {
                
                Text("Senha do Dia")
                    .font(.headline)
                
                Text(context.state.senha)
                    .font(.system(size: 40, weight: .bold))
                
                Text(context.state.data)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            
        } dynamicIsland: { context in
            
            DynamicIsland {
                
                DynamicIslandExpandedRegion(.center) {
                    
                    VStack {
                        Text("Senha")
                        Text(context.state.senha)
                            .font(.title)
                            .bold()
                    }
                    
                }
                
            } compactLeading: {
                Image(systemName: "lock.fill")
                
            } compactTrailing: {
                Text(context.state.senha.prefix(2))
                
            } minimal: {
                Image(systemName: "lock")
            }
        }
    }
}
