// ResultDetailView.swift

import SwiftUI

struct ResultDetailView: View {
    let result: AnalysisResult
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Cosine similarity gauge
                cosineGauge
                
                // Matrix display
                matrixTable
                
                // Raw output
                Text(result.formattedOutput())
                    .font(.system(.body, design: .monospaced))
                    .padding(8)
                    .background(Color(.controlBackgroundColor))
                    .cornerRadius(8)
            }
            .padding()
        }
    }
    
    private var cosineGauge: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Cosine Similarity (θ)")
                    .font(.headline)
                Spacer()
                Text(String(format: "%.4f", result.cosTheta))
                    .font(.title2)
                    .fontWeight(.bold)
                    .monospacedDigit()
            }
            
            // Gauge bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Background track
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(.controlColor))
                        .frame(height: 24)
                    
                    // Value fill
                    RoundedRectangle(cornerRadius: 8)
                        .fill(cosineColor)
                        .frame(width: min(geo.size.width, geo.size.width * result.cosTheta), height: 24)
                    
                    // Threshold marker at 0.3
                    Rectangle()
                        .fill(Color.white.opacity(0.7))
                        .frame(width: 2, height: 32)
                        .position(x: geo.size.width * 0.3, y: 12)
                    
                    Text("Threshold")
                        .font(.caption2)
                        .position(x: geo.size.width * 0.3, y: 36)
                }
            }
            .frame(height: 24)
            
            // Labels
            HStack {
                Text("0.0")
                    .font(.caption2)
                    .monospacedDigit()
                Spacer()
                Text("1.0")
                    .font(.caption2)
                    .monospacedDigit()
            }
            
            HStack {
                Image(systemName: result.isCoding ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundStyle(result.isCoding ? .green : .red)
                Text(result.isCoding ? "Coding sequence" : "Non-coding sequence")
                    .fontWeight(.semibold)
            }
        }
        .padding(8)
        .background(Color(.controlBackgroundColor))
        .cornerRadius(8)
    }
    
    private var cosineColor: Color {
        let v = max(0, min(1, result.cosTheta))
        if v > 0.3 {
            return Color.green.opacity(0.7)
        } else {
            return Color.orange.opacity(0.7)
        }
    }
    
    private var matrixTable: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Position Matrix (Varied)")
                .font(.headline)
            
            Table(result.matrixRows) {
                TableColumn("Position") { row in
                    Text(row.position)
                        .font(.system(.body, design: .monospaced))
                }
                .width(80)
                TableColumn("A") { row in
                    Text(String(format: "%.3f", row.a))
                        .monospacedDigit()
                }
                TableColumn("C") { row in
                    Text(String(format: "%.3f", row.c))
                        .monospacedDigit()
                }
                TableColumn("G") { row in
                    Text(String(format: "%.3f", row.g))
                        .monospacedDigit()
                }
                TableColumn("T") { row in
                    Text(String(format: "%.3f", row.t))
                        .monospacedDigit()
                }
                TableColumn("N") { row in
                    Text(String(format: "%.3f", row.n))
                        .monospacedDigit()
                }
            }
        }
        .padding(8)
        .background(Color(.controlBackgroundColor))
        .cornerRadius(8)
    }
}

// MARK: - Supporting types

private struct MatrixRow: Identifiable {
    let id = UUID()
    let position: String
    let a: Double, c: Double, g: Double, t: Double, n: Double
}

private extension AnalysisResult {
    var matrixRows: [MatrixRow] {
        var rows: [MatrixRow] = []
        for pos in 0..<3 {
            rows.append(MatrixRow(
                position: "Position \(pos + 1)",
                a: seqMatrix.counts[pos][0],
                c: seqMatrix.counts[pos][1],
                g: seqMatrix.counts[pos][2],
                t: seqMatrix.counts[pos][3],
                n: seqMatrix.counts[pos][4]
            ))
        }
        rows.append(MatrixRow(
            position: "Total",
            a: seqMatrix.counts[3][0],
            c: seqMatrix.counts[3][1],
            g: seqMatrix.counts[3][2],
            t: seqMatrix.counts[3][3],
            n: seqMatrix.counts[3][4]
        ))
        return rows
    }
}
