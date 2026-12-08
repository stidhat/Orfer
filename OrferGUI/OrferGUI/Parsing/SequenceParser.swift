// SequenceParser.swift

import Foundation

public enum FileFormat {
    case unknown
    case fasta, genbank, embl, dnastar
    case dnaStrider, dm5, gcg, plain
}

public struct SequenceParser {
    
    public static func detectFormat(from content: String) -> FileFormat {
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return .unknown }
        
        let firstChar = trimmed.first ?? " "
        
        switch firstChar {
        case ";": return .dnaStrider
        case ">": return .fasta
        case "O":
            let upper = trimmed.uppercased()
            if upper.hasPrefix("ORIGIN") { return .genbank }
            return .unknown
        case "S":
            let upper = trimmed.uppercased()
            if upper.hasPrefix("SQ") { return .embl }
            return .unknown
        case ".":
            if trimmed.hasPrefix("..") { return .gcg }
            return .unknown
        case "^":
            if trimmed.hasPrefix("^^") && trimmed.count > 2 {
                let thirdChar = trimmed[trimmed.index(trimmed.startIndex, offsetBy: 1)]
                if thirdChar == "\n" || thirdChar == "\r" { return .dnastar }
            }
            return .unknown
        default: return .plain
        }
    }
    
    public static func parse(content: String) throws -> String {
        let format = detectFormat(from: content)
        
        switch format {
        case .fasta: return parseFasta(content)
        case .genbank: return parseGenBank(content)
        case .embl: return parseEMBL(content)
        case .dnastar: return parseDnaStar(content)
        case .dnaStrider, .dm5, .gcg, .plain, .unknown:
            return skipCommentLines(content)
        }
    }
    
    private static func parseFasta(_ content: String) -> String {
        var sequence = ""
        for line in content.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix(">") { continue }
            sequence.append(contentsOf: trimmed.filter { baseCharacters.contains($0) })
        }
        return sequence
    }
    
    private static func parseGenBank(_ content: String) -> String {
        var sequence = ""
        var foundOrigin = false
        
        for line in content.components(separatedBy: .newlines) {
            let upper = line.uppercased().trimmingCharacters(in: .whitespaces)
            if !foundOrigin {
                if upper.hasPrefix("ORIGIN") { foundOrigin = true }
                continue
            }
            let cleaned = line.filter { baseCharacters.contains($0) }
            sequence.append(contentsOf: cleaned)
        }
        return sequence
    }
    
    private static func parseEMBL(_ content: String) -> String {
        var sequence = ""
        var foundSQ = false
        
        for line in content.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if !foundSQ {
                if trimmed.uppercased().hasPrefix("SQ") { foundSQ = true }
                continue
            }
            let cleaned = trimmed.filter { baseCharacters.contains($0) }
            sequence.append(contentsOf: cleaned)
        }
        return sequence
    }
    
    private static func parseDnaStar(_ content: String) -> String {
        var sequence = ""
        var foundDoubleCaret = false
        
        for line in content.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if !foundDoubleCaret {
                if trimmed.hasPrefix("^^") { foundDoubleCaret = true }
                continue
            }
            let cleaned = trimmed.filter { baseCharacters.contains($0) }
            sequence.append(contentsOf: cleaned)
        }
        return sequence
    }
    
    private static func skipCommentLines(_ content: String) -> String {
        var sequence = ""
        for line in content.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix(";") || trimmed.hasPrefix(">") { continue }
            guard !trimmed.isEmpty else { continue }
            let cleaned = trimmed.filter { baseCharacters.contains($0) }
            sequence.append(contentsOf: cleaned)
        }
        return sequence
    }
}
