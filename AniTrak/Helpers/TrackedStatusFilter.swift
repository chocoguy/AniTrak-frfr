import Foundation

enum TrackedStatusFilter: String, CaseIterable, Identifiable {
    case active = "Active"
    case all = "All"
    case watching = "Watching"
    case planToWatch = "Plan to Watch"
    case onHold = "On Hold"
    case completed = "Completed"
    case dropped = "Dropped"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .active: "hourglass"
        case .all: "list.bullet"
        case .watching: "play.circle"
        case .planToWatch: "bookmark"
        case .onHold: "pause.circle"
        case .completed: "checkmark.seal"
        case .dropped: "xmark.circle"
        }
    }

    func includes(_ status: String) -> Bool {
        switch self {
        case .all:
            true
        case .active:
            status != "completed" && status != "dropped"
        case .watching:
            status == "watching"
        case .planToWatch:
            status == "plan_to_watch"
        case .onHold:
            status == "on_hold"
        case .completed:
            status == "completed"
        case .dropped:
            status == "dropped"
        }
    }
}
