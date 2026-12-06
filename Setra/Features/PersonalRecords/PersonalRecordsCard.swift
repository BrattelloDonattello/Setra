
import SwiftUI

struct PersonalRecordsCard: View {
    let record: PersonalRecord
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "trophy.fill")
                    .foregroundStyle(.green)
                
                Text(record.exerciseName)
                    .font(.headline)
                    .foregroundStyle(.white)
                
                Spacer()
            }
            
            HStack(spacing: 0) {
                statistic(title: "Max Weight", value: "\(record.maxWeight.formatted()) kg")
                
                statistic(title: "Max Reps", value: "\(record.maxReps)")
                
                statistic(title: "Best Volume", value: "\(record.bestSetVolume.formatted()) kg")
            }
            
            Text("Last performed: \(record.achievedAt.formatted(date: .abbreviated, time: .omitted))")
                .font(.caption)
                .foregroundStyle(.gray)
        }
        .padding()
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    private func statistic(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.gray)
            
            Text(value)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(.green)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
