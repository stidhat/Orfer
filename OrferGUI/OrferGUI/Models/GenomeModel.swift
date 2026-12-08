// GenomeModel.swift

import Foundation

public struct GenomeModel {
    public var matrix: PositionMatrix
    
    public init() {
        matrix = PositionMatrix()
    }
    
    public mutating func load(from filePath: String) throws {
        let content = try String(contentsOfFile: filePath, encoding: .utf8)
        let lines = content.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        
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
            matrix.counts[row][4] = 0
            row += 1
        }
        
        guard row == 3 else {
            throw OrferError.genomeFileInvalid("genome.dat must contain 3 valid data lines")
        }
        matrix.totalBases()
    }
    
    public mutating func normalize() {
        matrix.normalize()
    }
    
    public mutating func variation() {
        matrix.variation()
    }
}
