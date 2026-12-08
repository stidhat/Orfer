// PlaceholderView.swift

import SwiftUI

struct PlaceholderView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "dna")
                .font(.system(size: 64))
                .foregroundStyle(.secondary)
            
            Text("ORFER - Open Reading Frame Analyzer")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Open a DNA sequence file to begin analysis.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            
            Text("Supports FASTA, GenBank, EMBL, DnaStar, and plain text formats.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
