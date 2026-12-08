// SequenceView.swift

import SwiftUI

struct SequenceView: View {
    let sequence: String
    let fileFormat: FileFormat
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Header info
                HStack {
                    Text("Sequence Information")
                        .font(.headline)
                    Spacer()
                    Text(fileFormatDescription)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.accentColor.opacity(0.2))
                        .cornerRadius(6)
                }
                
                Text("Length: \(sequence.count) bases")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                // Sequence display with codon grouping
                ScrollView(.horizontal) {
                    Text(formattedSequence)
                        .font(.system(.body, design: .monospaced))
                        .lineSpacing(4)
                }
                .padding(8)
                .background(Color(.controlBackgroundColor))
                .cornerRadius(8)
                
                // Base composition summary
                baseCompositionView
            }
            .padding()
        }
    }
    
    private var fileFormatDescription: String {
        switch fileFormat {
        case .fasta: return "FASTA"
        case .genbank: return "GenBank"
        case .embl: return "EMBL"
        case .dnastar: return "DnaStar"
        case .dnaStrider: return "DNA Strider"
        case .dm5: return "DM5"
        case .gcg: return "GCG"
        case .plain: return "Plain"
        case .unknown: return "Unknown"
        }
    }
    
    private var formattedSequence: String {
        let chars = Array(sequence.uppercased())
        var lines: [String] = []
        
        for chunkStart in stride(from: 0, to: chars.count, by: 60) {
            let chunkEnd = min(chunkStart + 60, chars.count)
            let chunk = Array(chars[chunkStart..<chunkEnd])
            
            var line = ""
            for (i, base) in chunk.enumerated() {
                if i % 3 == 0 && i > 0 {
                    line += " "
                }
                line.append(base)
            }
            lines.append(line)
        }
        
        return lines.joined(separator: "\n")
    }
    
    private var baseCompositionView: some View {
        let counts = baseCounts
        return VStack(alignment: .leading, spacing: 8) {
            Text("Base Composition")
                .font(.headline)
            
            ForEach(counts.indices, id: \.self) { index in
                let (base, count) = counts[index]
                HStack {
                    Text("\(base):")
                        .font(.system(.body, design: .monospaced))
                        .frame(width: 30, alignment: .leading)
                    
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Color(.controlColor)
                                .frame(height: 14)
                                .cornerRadius(7)
                            
                            Color.baseColor(for: base)
                                .frame(width: max(0, geo.size.width * (Double(count) / max(1, Double(sequence.count)))), height: 14)
                                .cornerRadius(7)
                        }
                    }
                    .frame(height: 14)
                    
                    Text(String(format: "%.1f%%", Double(count) / max(1, Double(sequence.count)) * 100))
                        .font(.caption)
                        .monospacedDigit()
                        .frame(width: 60, alignment: .trailing)
                }
            }
        }
    }
    
    private var baseCounts: [(String, Int)] {
        var counts: [String: Int] = ["A": 0, "C": 0, "G": 0, "T": 0, "N": 0]
        for base in sequence.uppercased() {
            if let b = Base(character: base) {
                counts[b.rawValue] = (counts[b.rawValue] ?? 0) + 1
            }
        }
        return [("A", counts["A"] ?? 0), ("C", counts["C"] ?? 0),
                ("G", counts["G"] ?? 0), ("T", counts["T"] ?? 0),
                ("N", counts["N"] ?? 0)]
    }
}

extension Color {
    static func baseColor(for base: String) -> Color {
        switch base {
        case "A": return .green
        case "C": return .blue
        case "G": return .orange
        case "T": return .red
        case "N": return .gray
        default: return .secondary
        }
    }
}
