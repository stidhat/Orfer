// OrferError.swift
// Error types for the Orfer library

import Foundation

public enum OrferError: LocalizedError {
    case fileNotFound(String)
    case fileReadError(String, Error?)
    case genomeFileInvalid(String)
    case insufficientMemory
    case endOfSequence(String)
    case invalidBaseCharacter(Character)
    case invalidArgument(String)
    
    public var errorDescription: String? {
        switch self {
        case .fileNotFound(let path):
            return "File not found: \(path)"
        case .fileReadError(let msg, let error):
            return "File read error: \(msg)\(error != nil ? " (\(error!))" : "")"
        case .genomeFileInvalid(let reason):
            return "Invalid genome file: \(reason)"
        case .insufficientMemory:
            return "Insufficient memory"
        case .endOfSequence(let msg):
            return msg
        case .invalidBaseCharacter(let c):
            return "Invalid base character: \(c)"
        case .invalidArgument(let msg):
            return "Invalid argument: \(msg)"
        }
    }
}
