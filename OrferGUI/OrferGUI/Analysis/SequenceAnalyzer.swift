// SequenceAnalyzer.swift

import Foundation

public struct SequenceAnalyzer {
    
    public static func extractSequence(from fileContent: String,
                                       start: Int = 0,
                                       end: Int = 0) throws -> String {
        let allBases = fileContent.filter { baseCharacters.contains($0) }
        
        if start <= 0 && end <= 0 {
            return String(allBases)
        }
        
        let actualStart = max(1, start)
        let actualEnd = end > 0 ? min(end, allBases.count) : allBases.count
        
        if actualStart > allBases.count {
            throw OrferError.endOfSequence("Start position \(actualStart) exceeds file length \(allBases.count)")
        }
        
        let startIndex = allBases.index(allBases.startIndex, offsetBy: actualStart - 1)
        let endIndex = allBases.index(startIndex, offsetBy: min(actualEnd - actualStart, allBases.count - actualStart))
        
        return String(allBases[startIndex..<endIndex])
    }
    
    public static func analyze(sequence: String, genome: GenomeModel) throws -> AnalysisResult {
        var seqMatrix = PositionMatrix()
        seqMatrix.build(from: sequence)
        
        var genomeMatrix = PositionMatrix()
        genomeMatrix.counts = genome.matrix.counts
        
        seqMatrix.totalBases()
        genomeMatrix.totalBases()
        
        seqMatrix.normalize()
        genomeMatrix.normalize()
        
        seqMatrix.variation()
        genomeMatrix.variation()
        
        let cosTheta = seqMatrix.cosineSimilarity(with: genomeMatrix)
        
        return AnalysisResult(
            sequence: sequence,
            seqMatrix: seqMatrix,
            cosTheta: cosTheta
        )
    }
}

public struct AnalysisResult {
    public let sequence: String
    public let seqMatrix: PositionMatrix
    public let cosTheta: Double
    
    public var isCoding: Bool {
        cosTheta > 0.3
    }
    
    public func formattedOutput() -> String {
        var output = ""
        output += "Sequence Length: \(sequence.count) bases\n"
        let lines = seqMatrix.formatted().components(separatedBy: "\n")
        if lines.count >= 3 {
            output += "Codon Position 1: \(lines[0])\n"
            output += "Codon Position 2: \(lines[1])\n"
            output += "Codon Position 3: \(lines[2])\n"
        }
        output += "Totals: \(seqMatrix.formattedTotals())\n"
        output += String(format: "Cos θ = %.6f\n", cosTheta)
        output += "Coding: \(isCoding ? "Yes" : "No")\n"
        return output
    }
}
