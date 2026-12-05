import SwiftUI

struct WorkoutSummaryView: View {
    
    let summary: WorkoutSummary
    let programName: String
    let onDone: () -> Void
    
    var body: some View {
        VStack(spacing: 28) {
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 76))
                .foregroundStyle(.green)
            
            VStack(spacing: 8) {
                Text("Workout Complete")
                    .font(.title2.bold())
                    .textCase(.uppercase)
                
                Text(programName)
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
            
            VStack(spacing: 16) {
                summaryRow(
                    title: "Duration",
                    value: formattedDuration
                )
                
                summaryRow(
                    title: "Exercises",
                    value: "\(summary.exercisesCount)"
                )
                
                summaryRow(
                    title: "Completed Sets",
                    value: "\(summary.completedSetsCount)"
                )
                
                summaryRow(
                    title: "Total Volume",
                    value: "\(summary.totalVolume.formatted()) kg"
                )
            }
            .padding()
            .background(.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            
            Spacer()
            
            Button(action: onDone) {
                Text("Done")
                    .font(.headline)
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.green)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
        .padding()
        .background(Color.black.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }
    
    private var formattedDuration: String {
        
        let totalMinutes = Int(summary.duration / 60)
        
        
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        
        return "\(minutes) min"
    }
    
    private func summaryRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            
            Spacer()
            
            Text(value)
                .fontWeight(.semibold)
        }
    }
}
