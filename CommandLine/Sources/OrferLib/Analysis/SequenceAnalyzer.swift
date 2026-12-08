// SequenceAnalyzer.swift
// Core analysis engine: builds matrices, computes cosine similarity

import Foundation

public struct SequenceAnalyzer {
    
    /// Extract a DNA sequence from a file content, optionally within a range.
    /// - Parameters:
    ///   - fileContent: The raw file content (may contain comments, headers, etc.)
    ///   - start: 1-based start position in the sequence (0 = entire file)
    ///   - end: 1-based end position in the sequence (0 = end of file)
    /// - Returns: The extracted DNA sequence string
    public static func extractSequence(from fileContent: String,
                                       start: Int = 0,
                                       end: Int = 0) throws -> String {
        // Parse out only base characters from the file content
        let allBases = fileContent.filter { baseCharacters.contains($0) }
        
        if start <= 0 && end <= 0 {
            // Read entire file for sequence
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
    
    /// Compute the full ORFER analysis for a sequence against a genome model.
    /// - Parameters:
    ///   - sequence: A DNA sequence string (uppercase ACGT...)
    ///   - genome: A loaded genome model
    /// - Returns: An AnalysisResult with all computed values
    public static func analyze(sequence: String, genome: GenomeModel) throws -> AnalysisResult {
        // Build sequence matrix
        var seqMatrix = PositionMatrix()
        seqMatrix.build(from: sequence)
        
        // Build genome matrix (copy from genome model)
        var genomeMatrix = PositionMatrix()
        genomeMatrix.counts = genome.matrix.counts
        
        // Compute totals
        seqMatrix.totalBases()
        genomeMatrix.totalBases()
        
        // Normalize both
        seqMatrix.normalize()
        genomeMatrix.normalize()
        
        // Apply variation to both
        seqMatrix.variation()
        genomeMatrix.variation()
        
        // Compute cosine similarity
        let cosTheta = seqMatrix.cosineSimilarity(with: genomeMatrix)
        
        return AnalysisResult(
            sequence: sequence,
            seqMatrix: seqMatrix,
            cosTheta: cosTheta
        )
    }
}

/// Result of a full ORFER analysis
public struct AnalysisResult {
    public let sequence: String
    public let seqMatrix: PositionMatrix
    public let cosTheta: Double
    
    /// Whether the sequence appears to be coding (cosine similarity > 0.3 is a common threshold)
    public var isCoding: Bool {
        cosTheta > 0.3
    }
    
    /// Formatted output for display
    public func formattedOutput() -> String {
        var output = ""
        output += "Sequence Length: \(sequence.count) bases\n"
        output += "Codon Position 1: \(seqMatrix.formatted().components(separatedBy: "\n")[0])\n"
        output += "Codon Position 2: \(seqMatrix.formatted().components(separatedBy: "\n")[1])\n"
        output += "Codon Position 3: \(seqMatrix.formatted().components(separatedBy: "\n")[2])\n"
        output += "Totals: \(seqMatrix.formattedTotals())\n"
        output += String(format: "Cos θ = %.6f\n", cosTheta)
        output += "Coding: \(isCoding ? "Yes" : "No")\n"
        return output
    }
}
