// GenomeModel.swift
// Reads and represents the reference genome model from genome.dat

import Foundation

/// Reference genome model with expected nucleotide distributions
/// per codon position. Loaded from genome.dat.
public struct GenomeModel {
    /// 3×5 matrix: 3 codon positions × 5 bases (A, C, G, T, N)
    public var matrix: PositionMatrix
    
    public init() {
        matrix = PositionMatrix()
    }
    
    /// Load genome model from a file (genome.dat format)
    /// Format: 3 lines, each with 4 floats + 1 int
    ///   <A> <C> <G> <T> <padding>
    public mutating func load(from filePath: String) throws {
        let content = try String(contentsOfFile: filePath, encoding: .utf8)
        let lines = content.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        
        guard lines.count >= 3 else {
            throw OrferError.genomeFileInvalid("genome.dat must have at least 3 data lines")
        }
        
        var row = 0
        for line in lines where row < 3 {
            let parts = line.components(separatedBy: .whitespaces)
                .filter { !$0.isEmpty }
            
            // Skip header lines (e.g., "A    C    G    T")
            if parts.count < 4 { continue }
            
            // Try to parse as numbers; skip lines that aren't numeric
            var allNumeric = true
            var values: [Double] = []
            for part in parts.prefix(4) {
                guard let value = Double(part) else {
                    allNumeric = false
                    break
                }
                values.append(value)
            }
            guard allNumeric, values.count == 4 else { continue }
            
            for col in 0..<4 {
                matrix.counts[row][col] = values[col]
            }
            matrix.counts[row][4] = 0  // N is always 0 in genome.dat
            row += 1
        }
        
        // Compute totals
        matrix.totalBases()
    }
    
    /// Normalize the genome model (in-place)
    public mutating func normalize() {
        matrix.normalize()
    }
    
    /// Apply variation (in-place)
    public mutating func variation() {
        matrix.variation()
    }
}
