// ReverseComplement.swift
// Reverse complement of DNA sequences, including IUPAC ambiguity codes

import Foundation

public func reverseComplement(of sequence: String) -> String {
    let complementMap: [Character: Character] = [
        "A": "T", "a": "t",
        "C": "G", "c": "g",
        "G": "C", "g": "g",
        "T": "A", "t": "a",
        "U": "A", "u": "a",
        "P": "Y", "p": "y",
        "Y": "P", "y": "p",
        "M": "K", "m": "k",
        "K": "M", "k": "m",
        "H": "D", "h": "d",
        "B": "V", "b": "v",
        "V": "B", "v": "b",
        "D": "H", "d": "h",
        "R": "Y", "r": "y",
        "N": "N", "n": "n",
    ]
    
    return String(sequence.reversed().compactMap { complementMap[$0] ?? $0 })
}
