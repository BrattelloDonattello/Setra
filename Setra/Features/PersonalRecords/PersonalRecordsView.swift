import SwiftUI

struct PersonalRecordsView: View {
    @State private var viewModel: PersonalRecordsViewModel
    
    @Environment(AppCoordinator.self) private var coordinator
    
    init(viewModel: PersonalRecordsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            Group {
                if viewModel.isLoading {
                    ProgressView()
                        .tint(.green)
                } else if let error = viewModel.errorMessage {
                    ContentUnavailableView("Something went wrong", systemImage: "exclamationmark.triangle", description: Text(error))
                } else if viewModel.records.isEmpty {
                    ContentUnavailableView("No Personal Records", systemImage: "trophy", description: Text("Complete workouts to collect your records."))
                } else {
                    recordsList
                }
            }
        }
        .navigationTitle("Personal Records")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadRecords()
        }
    }
    
    private var recordsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.records) { record in
                    PersonalRecordsCard(record: record)
                }
            }
            .padding()
        }
    }
}
