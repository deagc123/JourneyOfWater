import Foundation

enum StoryStage: CaseIterable {
    case title
    case introEarth
    case freshwaterPie
    case dirtyRiver
    case filterSolids
    case carbonMaze
    case sedimentation
    case disinfection
    case homeCup
    case ending

    func next() -> StoryStage {
        let all = StoryStage.allCases
        guard let index = all.firstIndex(of: self),
              index + 1 < all.count else {
            return self
        }
        return all[index + 1]
    }
}

