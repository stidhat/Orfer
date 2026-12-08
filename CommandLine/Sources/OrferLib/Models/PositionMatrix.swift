// PositionMatrix.swift
// Represents the 4×5 matrix: 3 codon positions (rows 0-2) + total (row 3)
// Columns: A, C, G, T, N

import Foundation

/// Base index mapping: A=0, C=1, G=2, T=3, N=4
private let baseIndexMap: [String: Int] = ["A": 0, "C": 1, "G": 2, "T": 3, "N": 4]

/// Raw count matrix: 4 rows (3 positions + total), 5 columns (A, C, G, T, N)
public struct PositionMatrix {
    /// Raw counts: matrix[position][base]
    public var counts: [[Double]]
    
    /// Total counts per base (row 3), computed by totalBases()
    public var totals: [Double] {
        counts[3]
    }
    
    public init() {
        counts = Array(repeating: Array(repeating: 0.0, count: 5), count: 4)
    }
    
    /// Initialize from a DNA sequence string
    public mutating func build(from sequence: String) {
        // Reset
        counts = Array(repeating: Array(repeating: 0.0, count: 5), count: 4)
        
        for (index, char) in sequence.uppercased().enumerated() {
            let position = index % 3
            let base = Base(character: char)
            
            if let base = base {
                // Map base enum to column index (A=0, C=1, G=2, T=3, N=4)
                if let baseIndex = baseIndexMap[base.rawValue] {
                    counts[position][baseIndex] += 1.0
                }
            } else if iupacToN.contains(char) {
                counts[position][4] += 1.0  // N column
            } else {
                // Skip non-base characters (numbers, whitespace, etc.)
                continue
            }
        }
        
        // Compute totals (row 3 = sum of rows 0-2)
        totalBases()
    }
    
    /// Sum columns 0-2 into column 3 (row 3 = totals)
    public mutating func totalBases() {
        for col in 0..<5 {
            counts[3][col] = 0
            for row in 0..<3 {
                counts[3][col] += counts[row][col]
            }
        }
    }
    
    /// Normalize: divide each element by its column total (row 3)
    /// If column total is 0, use 1 to avoid division by zero
    public mutating func normalize() {
        for col in 0..<5 {
            let total = counts[3][col] == 0 ? 1.0 : counts[3][col]
            for row in 0..<3 {
                counts[row][col] /= total
            }
        }
    }
    
    /// Variation: subtract 1/3 from each element (positions 0-2)
    public mutating func variation() {
        for row in 0..<3 {
            for col in 0..<5 {
                counts[row][col] -= (1.0 / 3.0)
            }
        }
    }
    
    /// Compute squared magnitude (L2 norm) of the 3×5 sub-matrix
    public func squared() -> Double {
        var sum = 0.0
        for row in 0..<3 {
            for col in 0..<5 {
                sum += counts[row][col] * counts[row][col]
            }
        }
        return sqrt(sum)
    }
    
    /// Compute dot product with another matrix (positions 0-2 only)
    public func dotProduct(with other: PositionMatrix) -> Double {
        var sum = 0.0
        for row in 0..<3 {
            for col in 0..<5 {
                sum += counts[row][col] * other.counts[row][col]
            }
        }
        return sum
    }
    
    /// Compute cosine similarity between this and another matrix
    /// (both must be varied)
    public func cosineSimilarity(with other: PositionMatrix) -> Double {
        let barSelf = squared()
        let barOther = other.squared()
        guard barSelf > 0 && barOther > 0 else { return 0.0 }
        let sumXY = dotProduct(with: other)
        return sumXY / (barSelf * barOther)
    }
    
    /// Format the matrix as a string for display
    public func formatted() -> String {
        var lines: [String] = []
        for row in 0..<3 {
            let line = String(format: "%8.3f %8.3f %8.3f %8.3f %8.3f",
                              counts[row][0], counts[row][1],
                              counts[row][2], counts[row][3],
                              counts[row][4])
            lines.append(line)
        }
        return lines.joined(separator: "\n")
    }
    
    /// Format the totals row
    public func formattedTotals() -> String {
        String(format: "%8.0f %8.0f %8.0f %8.0f %8.0f",
               counts[3][0], counts[3][1],
               counts[3][2], counts[3][3],
               counts[3][4])
    }
}
