// BatchProcessor.swift
// Process multiple sequence pairs from a batch file

import Foundation

public struct BatchRecord {
    public var start: Int
    public var end: Int
    public var reverse: Bool
    
    public init(start: Int = 0, end: Int = 0, reverse: Bool = false) {
        self.start = start
        self.end = end
        self.reverse = reverse
    }
}

public struct BatchProcessor {
    
    /// Parse a batch file and return sequence records.
    /// Format: each line has "start end [r]" where r means reverse complement.
    public static func parseBatchFile(at path: String) throws -> [BatchRecord] {
        let content = try String(contentsOfFile: path, encoding: .utf8)
        var records: [BatchRecord] = []
        
        for line in content.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            
            // Skip comment lines (starting with >)
            guard !trimmed.hasPrefix(">"), !trimmed.isEmpty else { continue }
            
            let parts = trimmed.components(separatedBy: .whitespaces)
                .filter { !$0.isEmpty }
            
            guard parts.count >= 2 else { continue }
            
            guard let start = Int(parts[0]), let end = Int(parts[1]) else { continue }
            
            // Validate: start and end must be > 0
            guard start > 0 && end > 0 else {
                throw OrferError.invalidArgument("Start and end must be positive integers")
            }
            
            // If start > end, swap them
            var actualStart = start
            var actualEnd = end
            if actualStart >= actualEnd {
                swap(&actualStart, &actualEnd)
            }
            
            // Check for 'r' flag
            var isReverse = false
            if parts.count >= 3, parts[2].lowercased() == "r" {
                isReverse = true
            }
            
            records.append(BatchRecord(start: actualStart, end: actualEnd, reverse: isReverse))
        }
        
        return records
    }
}
