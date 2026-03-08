import ActivityKit

struct SenhaActivityAttributes: ActivityAttributes {
    
    public struct ContentState: Codable, Hashable {
        var senha: String
        var data: String
    }
}
