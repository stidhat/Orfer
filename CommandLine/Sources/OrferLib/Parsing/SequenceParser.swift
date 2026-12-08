// SequenceParser.swift
// Parses various bioinformatics file formats and extracts DNA sequences

import Foundation

public enum FileFormat {
    case unknown
    case fasta        // >header\nsequence
    case genbank      // ORIGIN line
    case embl         // SQ line followed by sequence
    case dnastar      // ^^ followed by newline
    case dnaStrider   // ; comment on first line
    case dm5          // > comment on first line
    case gcg          // .. on a line
    case plain        // plain sequence, no headers
}

public struct SequenceParser {
    
    /// Detect the file format from the first few characters
    public static func detectFormat(from content: String) -> FileFormat {
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return .unknown }
        
        // Check first non-whitespace character(s)
        let firstChar = trimmed.first ?? " "
        
        switch firstChar {
        case ";":
            return .dnaStrider
        case ">":
            return .fasta
        case "O":
            // Check for "ORIGIN" (GenBank)
            let upper = trimmed.uppercased()
            if upper.hasPrefix("ORIGIN") {
                return .genbank
            }
            return .unknown
        case "S":
            // Check for "SQ" (EMBL)
            let upper = trimmed.uppercased()
            if upper.hasPrefix("SQ") {
                return .embl
            }
            return .unknown
        case ".":
            // GCG format: line starts with ".."
            if trimmed.hasPrefix("..") {
                return .gcg
            }
            return .unknown
        case "^":
            // DnaStar: "^^" followed by newline
            if trimmed.hasPrefix("^^") && trimmed.count > 2 {
                let thirdChar = trimmed[trimmed.index(trimmed.startIndex, offsetBy: 1)]
                if thirdChar == "\n" || thirdChar == "\r" {
                    return .dnastar
                }
            }
            return .unknown
        default:
            return .plain
        }
    }
    
    /// Parse a file content and extract the raw sequence (base characters only).
    /// Handles comments, headers, and various formats.
    public static func parse(content: String) throws -> String {
        let format = detectFormat(from: content)
        
        switch format {
        case .fasta:
            return parseFasta(content)
        case .genbank:
            return parseGenBank(content)
        case .embl:
            return parseEMBL(content)
        case .dnastar:
            return parseDnaStar(content)
        case .dnaStrider, .dm5:
            return skipCommentLines(content)
        case .gcg:
            return skipGCGHeader(content)
        case .plain:
            return skipCommentLines(content)
        case .unknown:
            return skipCommentLines(content)
        }
    }
    
    // MARK: - Format-specific parsers
    
    private static func parseFasta(_ content: String) -> String {
        // FASTA: lines starting with > are headers, rest are sequence
        var sequence = ""
        for line in content.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix(">") {
                continue  // Skip header line
            }
            sequence.append(contentsOf: trimmed.filter { baseCharacters.contains($0) })
        }
        return sequence
    }
    
    private static func parseGenBank(_ content: String) -> String {
        // GenBank: skip until "ORIGIN" line, then read sequence
        var sequence = ""
        var foundOrigin = false
        
        for line in content.components(separatedBy: .newlines) {
            let upper = line.uppercased().trimmingCharacters(in: .whitespaces)
            
            if !foundOrigin {
                if upper.hasPrefix("ORIGIN") {
                    foundOrigin = true
                }
                continue
            }
            
            // Parse GenBank sequence lines: "   1  ATGC..."
            // Remove position numbers and spaces, keep only bases
            let cleaned = line.filter { baseCharacters.contains($0) }
            sequence.append(contentsOf: cleaned)
        }
        
        return sequence
    }
    
    private static func parseEMBL(_ content: String) -> String {
        // EMBL: skip until "SQ" line, then read sequence
        var sequence = ""
        var foundSQ = false
        
        for line in content.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            
            if !foundSQ {
                let upper = trimmed.uppercased()
                if upper.hasPrefix("SQ") {
                    foundSQ = true
                }
                continue
            }
            
            let cleaned = trimmed.filter { baseCharacters.contains($0) }
            sequence.append(contentsOf: cleaned)
        }
        
        return sequence
    }
    
    private static func parseDnaStar(_ content: String) -> String {
        // DnaStar: "^^" on first line, then sequence
        var sequence = ""
        var foundDoubleCaret = false
        
        for line in content.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            
            if !foundDoubleCaret {
                if trimmed.hasPrefix("^^") {
                    foundDoubleCaret = true
                }
                continue
            }
            
            let cleaned = trimmed.filter { baseCharacters.contains($0) }
            sequence.append(contentsOf: cleaned)
        }
        
        return sequence
    }
    
    private static func skipCommentLines(_ content: String) -> String {
        // Skip lines starting with ; or > (comments)
        var sequence = ""
        
        for line in content.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            
            // Skip comment lines
            if trimmed.hasPrefix(";") || trimmed.hasPrefix(">") {
                continue
            }
            
            // Skip empty lines
            guard !trimmed.isEmpty else { continue }
            
            // Extract base characters
            let cleaned = trimmed.filter { baseCharacters.contains($0) }
            sequence.append(contentsOf: cleaned)
        }
        
        return sequence
    }
    
    private static func skipGCGHeader(_ content: String) -> String {
        // GCG: skip lines starting with ".."
        var sequence = ""
        var foundDoubleDot = false
        
        for line in content.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            
            if !foundDoubleDot {
                if trimmed.hasPrefix("..") {
                    foundDoubleDot = true
                }
                continue
            }
            
            let cleaned = trimmed.filter { baseCharacters.contains($0) }
            sequence.append(contentsOf: cleaned)
        }
        
        return sequence
    }
}
