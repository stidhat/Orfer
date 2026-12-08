// PositionMatrix.swift

import Foundation

/// Base index mapping: A=0, C=1, G=2, T=3, N=4
private let baseIndexMap: [String: Int] = ["A": 0, "C": 1, "G": 2, "T": 3, "N": 4]

/// Raw count matrix: 4 rows (3 positions + total), 5 columns (A, C, G, T, N)
public struct PositionMatrix {
    public var counts: [[Double]]
    public var totals: [Double] { counts[3] }
    
    public init() {
        counts = Array(repeating: Array(repeating: 0.0, count: 5), count: 4)
    }
    
    public mutating func build(from sequence: String) {
        counts = Array(repeating: Array(repeating: 0.0, count: 5), count: 4)
        
        for (index, char) in sequence.uppercased().enumerated() {
            let position = index % 3
            let base = Base(character: char)
            
            if let base = base {
                if let baseIndex = baseIndexMap[base.rawValue] {
                    counts[position][baseIndex] += 1.0
                }
            } else if iupacToN.contains(char) {
                counts[position][4] += 1.0
            } else {
                continue
            }
        }
        totalBases()
    }
    
    public mutating func totalBases() {
        for col in 0..<5 {
            counts[3][col] = 0
            for row in 0..<3 {
                counts[3][col] += counts[row][col]
            }
        }
    }
    
    public mutating func normalize() {
        for col in 0..<5 {
            let total = counts[3][col] == 0 ? 1.0 : counts[3][col]
            for row in 0..<3 {
                counts[row][col] /= total
            }
        }
    }
    
    public mutating func variation() {
        for row in 0..<3 {
            for col in 0..<5 {
                counts[row][col] -= (1.0 / 3.0)
            }
        }
    }
    
    public func squared() -> Double {
        var sum = 0.0
        for row in 0..<3 {
            for col in 0..<5 {
                sum += counts[row][col] * counts[row][col]
            }
        }
        return sqrt(sum)
    }
    
    public func dotProduct(with other: PositionMatrix) -> Double {
        var sum = 0.0
        for row in 0..<3 {
            for col in 0..<5 {
                sum += counts[row][col] * other.counts[row][col]
            }
        }
        return sum
    }
    
    public func cosineSimilarity(with other: PositionMatrix) -> Double {
        let barSelf = squared()
        let barOther = other.squared()
        guard barSelf > 0 && barOther > 0 else { return 0.0 }
        let sumXY = dotProduct(with: other)
        return sumXY / (barSelf * barOther)
    }
    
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
    
    public func formattedTotals() -> String {
        String(format: "%8.0f %8.0f %8.0f %8.0f %8.0f",
               counts[3][0], counts[3][1],
               counts[3][2], counts[3][3],
               counts[3][4])
    }
}
