import Foundation

protocol CalculatePersonalRecordsUseCase {
    func execute(workouts: [WorkoutSession]) -> [PersonalRecord]
}

final class DefaultCalculatePersonalRecordsUseCase: CalculatePersonalRecordsUseCase {
    func execute(workouts: [WorkoutSession]) -> [PersonalRecord] {
        let completedWorkouts = workouts.filter {
            $0.finishedAt != nil
        }
        
        let exerciseGroups = Dictionary(
            grouping: completedWorkouts.flatMap { workout in
                workout.exercises.map { exercise in
                    (workout: workout, exercise: exercise)
                }
            },
            by: { $0.exercise.exerciseID }
        )
        
        return exerciseGroups.compactMap { exerciseID, entries in
            let completedSets = entries.flatMap { entry in
                entry.exercise.sets
                    .filter { $0.isCompleted }
                    .map { set in
                        (
                            set: set,
                            date: entry.workout.finishedAt ?? entry.workout.startedAt,
                            exerciseName: entry.exercise.exerciseName
                        )
                    }
            }
            
            guard !completedSets.isEmpty else {
                return nil
            }
            
            let maxWeight = completedSets.map {
                $0.set.weight
            }.max() ?? 0
            
            let maxReps = completedSets.map {
                $0.set.reps
            }.max() ?? 0
            
            let bestSet = completedSets.max {
                $0.set.weight * Double($0.set.reps)
                <
                $1.set.weight * Double($1.set.reps)
            }
            
            let latestRecord = completedSets.max{
                $0.date < $1.date
            }
            
            return PersonalRecord(
                id: UUID(),
                exerciseID: exerciseID,
                exerciseName: latestRecord?.exerciseName ?? "",
                maxWeight: maxWeight,
                maxReps: maxReps,
                bestSetVolume: (
                        bestSet?.set.weight ?? 0 * Double(bestSet?.set.reps ?? 0)
                ),
                achievedAt: latestRecord?.date ?? Date())
        }
    }
}
