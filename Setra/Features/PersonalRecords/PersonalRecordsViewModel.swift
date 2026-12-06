import Foundation
import Observation

@MainActor
@Observable
final class PersonalRecordsViewModel {
    private let workoutRepository: WorkoutRepository
    private let calculatePersonalRecordsUseCase: CalculatePersonalRecordsUseCase
    
    private(set) var records: [PersonalRecord] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    
    init(
        workoutRepository: WorkoutRepository,
        calculatePersonalRecordsUseCase: CalculatePersonalRecordsUseCase
    ) {
        self.workoutRepository = workoutRepository
        self.calculatePersonalRecordsUseCase = calculatePersonalRecordsUseCase
    }
    
    func loadRecords() async {
        isLoading = true
        errorMessage = nil
        
        defer {
            isLoading = false
        }
        
        do {
            let workouts = try await workoutRepository.fetchHistory()
            
            records = calculatePersonalRecordsUseCase
                .execute(workouts: workouts)
                .sorted { $0.exerciseName < $1.exerciseName }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
