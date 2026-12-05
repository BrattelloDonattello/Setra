import SwiftUI

struct ActiveWorkoutView: View {
    @Environment(AppCoordinator.self) private var coordinator
    
    @State private var viewModel: ActiveWorkoutViewModel
    
    init(viewModel: ActiveWorkoutViewModel) {
        _viewModel = State(initialValue: viewModel)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                timerSection
                
                ForEach(
                    viewModel.workout.exercises.sorted {
                        $0.order < $1.order
                    }
                ) { exercise in
                    workoutExerciseCard(exercise)
                }
                
                finishButton
            }
            .padding()
        }
        .navigationTitle(viewModel.workout.programName)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadPreviousPerfomance()
        }
        .sheet(isPresented: $viewModel.isShowingSummary) {
            if let summary = viewModel.workoutSummary {
                WorkoutSummaryView(summary: summary, programName: viewModel.workout.programName) {
                    viewModel.isShowingSummary = false
                    coordinator.pop()
                }
            }
        }
        .alert(
            "Unable to finish workout§",
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil }
                }
            )
        ) {
            Button("OK", role: .cancel) {
                viewModel.errorMessage = nil
            }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }

    }
    
    @ViewBuilder
    private func workoutExerciseCard(_ exercise: WorkoutExercise) -> some View {
        VStack(alignment: .leading, spacing: 17) {
            Text(exercise.exerciseName)
                .font(.title3.bold())
            
            setHeader
            
            ForEach(
                Array(exercise.sets.sorted {
                    $0.order < $1.order
                }.enumerated()), id: \.element.id
            ) { index, workoutSet in
                WorkoutSetRow(
                    setNumber: index + 1,
                    workotuSet: workoutSet,
                    previousSet: viewModel.previousSet(exerciseID: exercise.exerciseID, setIndex: index),
                    onWeightChanged: { weight in
                        viewModel.updateWeight(exerciseID: exercise.id, setID: workoutSet.id, weight: weight)
                    },
                    onRepsChanged: { reps in
                        viewModel.updateReps(exerciseID: exercise.id, setID: workoutSet.id, reps: reps)
                    },
                    onComplete: {
                        viewModel.toggleSetCompletion(exerciseID: exercise.id, setID: workoutSet.id)
                    }
                )
            }
            
            Button {
                viewModel.addSet(exerciseID: exercise.id)
            } label: {
                Label("Add Set", systemImage: "plus.circle")
            }
        }
        .padding()
        .background(Color.secondary.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
    
    private var timerSection: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            Text(viewModel.formattedElapsedTime(currentDate: context.date))
                .font(.system(size: 40, weight: .bold, design: .rounded))
                .monospacedDigit()
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
        }
    }
    
    private var setHeader: some View {
        HStack {
            Text("SET")
                .frame(width: 30)
            
            Text("LAST")
                .frame(width: 75)
            
            Spacer(minLength: 0)
            
            Text("KG")
                .frame(width: 65)
            
            Text("REPS")
                .frame(width: 65)
            
            Text("")
                .frame(width: 30)
        }
        .font(.caption)
        .foregroundStyle(.secondary)
    }
    
    private var finishButton: some View {
        Button {
            Task {
                await viewModel.finishWorkout()
            }
        } label: {
            HStack {
                if viewModel.isFinishingWorkout {
                    ProgressView()
                        .tint(.black)
                } else {
                    Text("Finish Workout")
                        .font(.headline)
                }
            }
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(.green)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .disabled(viewModel.isFinishingWorkout)
    }
}
