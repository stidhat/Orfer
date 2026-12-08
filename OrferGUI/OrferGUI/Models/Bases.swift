// Bases.swift
// Core nucleotide base enumeration

import Foundation

public enum Base: String, CaseIterable {
    case A = "A"
    case C = "C"
    case G = "G"
    case T = "T"
    case N = "N"
    
    public init?(character: Character) {
        switch character {
        case "A", "a": self = .A
        case "C", "c": self = .C
        case "G", "g": self = .G
        case "T", "t", "U", "u": self = .T
        case "N", "n": self = .N
        default: return nil
        }
    }
}

public let iupacToN: Set<Character> = [
    "N", "n", "P", "p", "Y", "y", "W", "w",
    "S", "s", "M", "m", "K", "k", "H", "h",
    "B", "b", "V", "v", "D", "d", "R", "r"
]

public let baseCharacters: Set<Character> = {
    var set: Set<Character> = []
    for base in Base.allCases {
        set.insert(base.rawValue.first!)
    }
    for ch in iupacToN {
        set.insert(ch)
    }
    set.insert("-")
    set.insert("+")
    set.insert(",")
    return set
}()
