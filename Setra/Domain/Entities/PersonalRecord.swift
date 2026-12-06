import Foundation

struct PersonalRecord: Identifiable, Hashable {
    let id: UUID
    
    let exerciseID: UUID
    let exerciseName: String
    
    let maxWeight: Double
    let maxReps: Int
    let bestSetVolume: Double
    
    let achievedAt: Date
    
    init(
        id: UUID,
        exerciseID: UUID,
        exerciseName: String,
        maxWeight: Double,
        maxReps: Int,
        bestSetVolume: Double,
        achievedAt: Date
    ) {
        self.id = id
        self.exerciseID = exerciseID
        self.exerciseName = exerciseName
        self.maxWeight = maxWeight
        self.maxReps = maxReps
        self.bestSetVolume = bestSetVolume
        self.achievedAt = achievedAt
    }
}
