import Foundation

protocol CalculateWorkoutSummaryUseCase {
    func execute(workout: WorkoutSession) -> WorkoutSummary
}

final class DefaultCalculateWorkoutSummaryUseCase: CalculateWorkoutSummaryUseCase {
    func execute(workout: WorkoutSession) -> WorkoutSummary {
        let duration: TimeInterval
        
        if let finishedAt = workout.finishedAt {
            duration = finishedAt.timeIntervalSince(workout.startedAt)
        } else {
            duration = Date().timeIntervalSince(workout.startedAt)
        }
        
        let completedExercises = workout.exercises.filter {
            $0.sets.contains(where: { $0.isCompleted })
        }
        
        let completedSets = workout.exercises
            .flatMap { $0.sets }
            .filter { $0.isCompleted }
        
        let totalVolume = completedSets.reduce(0.0) { result, set in
            result + (set.weight * Double(set.reps))
        }
        
        return WorkoutSummary(
            duration: duration,
            exercisesCount: completedExercises.count,
            completedSetsCount: completedSets.count,
            totalVolume: totalVolume
        )
    }
}
