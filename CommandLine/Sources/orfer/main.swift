#!/usr/bin/env swift
// orfer.swift
// Command-line interface for ORFER sequence analysis
// Translated from the original C program

import Foundation
@_exported import OrferLib

// MARK: - Usage

func printUsage() {
    print("orfer [-befhnrs] <input> <output>")
    print("\t<input>  -  input filename, can leave blank")
    print("\t<output> -  output filename, can leave blank")
    print("\n\tSwitches:")
    print("\t-b <file> -  batch process from <file>")
    print("\t-e #      -  read to position # in file")
    print("\t-f <file> -  save the sequence used to file")
    print("\t-h        -  this help screen")
    print("\t-n        -  do not run analysis")
    print("\t-r        -  reverse complement sequence before using")
    print("\t-s #      -  read starting from position # in file")
}

// MARK: - Main

func main() {
    let args = Array(CommandLine.arguments.dropFirst())  // Skip program name
    
    var inputFile: String? = nil
    var outputFile: String? = nil
    var batchFile: String? = nil
    var saveFile: String? = nil
    var startPos: Int = 0
    var endPos: Int = 0
    var reverse = false
    var noAnalysis = false
    var showHelp = false
    
    var i = 0
    while i < args.count {
        let arg = args[i]
        
        if arg.hasPrefix("-") || arg.hasPrefix("/") {
            let option = arg.trimmingCharacters(in: CharacterSet(charactersIn: "-/"))
            
            switch option {
            case "b":
                i += 1
                if i < args.count {
                    batchFile = args[i]
                } else {
                    print("Error: -b requires a filename argument")
                    exit(1)
                }
                
            case "e":
                i += 1
                if i < args.count, let val = Int(args[i]) {
                    endPos = val
                    print("End position = \(endPos)")
                    if endPos <= 0 {
                        print("End value not specified or is not valid")
                        printUsage()
                        exit(1)
                    }
                } else {
                    print("End value not specified or is not valid")
                    printUsage()
                    exit(1)
                }
                
            case "f":
                i += 1
                if i < args.count {
                    saveFile = args[i]
                } else {
                    print("Error: -f requires a filename argument")
                    exit(1)
                }
                
            case "h":
                showHelp = true
                
            case "n":
                noAnalysis = true
                
            case "r":
                reverse = true
                
            case "s":
                i += 1
                if i < args.count, let val = Int(args[i]) {
                    startPos = val
                    print("Start position = \(startPos)")
                    if startPos <= 0 {
                        print("Start value not specified or is invalid")
                        printUsage()
                        exit(1)
                    }
                } else {
                    print("Start value not specified or is invalid")
                    printUsage()
                    exit(1)
                }
                
            case "?":
                fallthrough
            default:
                print("Options specified invalid or incomplete.")
                printUsage()
                exit(1)
            }
        } else {
            // Positional argument: input file (or output file)
            if inputFile == nil {
                inputFile = arg
            } else if outputFile == nil && batchFile == nil {
                outputFile = arg
            }
        }
        
        i += 1
    }
    
    // Show help if requested
    if showHelp {
        printUsage()
        exit(0)
    }
    
    // Handle batch mode
    if batchFile != nil {
        runBatchMode(inputFile: inputFile, batchFile: batchFile!, outputFile: outputFile)
        return
    }
    
    // Handle normal mode
    runNormalMode(inputFile: inputFile, outputFile: outputFile,
                  startPos: startPos, endPos: endPos,
                  reverse: reverse, noAnalysis: noAnalysis,
                  saveFile: saveFile)
}

// MARK: - Normal Mode

func runNormalMode(inputFile: String?, outputFile: String?,
                   startPos: Int, endPos: Int,
                   reverse: Bool, noAnalysis: Bool,
                   saveFile: String?) {
    
    // Get input file
    let inputPath = promptForFile(name: "input", defaultPath: inputFile)
    let inputContent = try! String(contentsOfFile: inputPath, encoding: .utf8)
    print("Input File: \(inputPath)")
    
    // Save file (if specified)
    if let savePath = saveFile {
        do {
            // Create the file first, then write to it
            let url = URL(fileURLWithPath: savePath)
            try "".write(to: url, atomically: true, encoding: .utf8)
            let handle = try FileHandle(forWritingTo: url)
            defer { try? handle.close() }
            
            let header = ">\(inputPath)\n"
            handle.write(header.data(using: .utf8)!)
            
            // Extract and save sequence
            let sequence = try SequenceParser.parse(content: inputContent)
            let extracted = try SequenceAnalyzer.extractSequence(from: sequence, start: startPos, end: endPos)
            let finalSequence = reverse ? reverseComplement(of: extracted) : extracted
            
            if startPos > 0 {
                let info = ">\n>Start = \(startPos)\tEnd = \(endPos)\n"
                handle.write(info.data(using: .utf8)!)
            }
            
            let formatted = finalSequence.enumerated().map { (i, c) -> Character in
                (i + 1) % 61 == 0 ? "\n" : c
            }.map { String($0) }.joined()
            handle.write(formatted.data(using: .utf8)!)
            handle.write("\n".data(using: .utf8)!)
        } catch {
            print("Warning: Could not save sequence: \(error)")
        }
    }
    
    // Extract sequence
    let sequence = try! SequenceParser.parse(content: inputContent)
    let extracted = try! SequenceAnalyzer.extractSequence(from: sequence, start: startPos, end: endPos)
    
    // Reverse complement if requested
    let finalSequence = reverse ? reverseComplement(of: extracted) : extracted
    
    // Run analysis if not skipped
    if !noAnalysis {
        print("Sequence: \(finalSequence.prefix(80))\(finalSequence.count > 80 ? "..." : "")")
        print("Length: \(finalSequence.count) bases\n")
        
        // Load genome model
        var genome = GenomeModel()
        let genomePath = "genome.dat"
        do {
            try genome.load(from: genomePath)
        } catch {
            print("Warning: Could not load \(genomePath): \(error)")
            print("Using default genome model.\n")
        }
        
        // Run analysis
        do {
            let result = try SequenceAnalyzer.analyze(sequence: finalSequence, genome: genome)
            print("=== Analysis Result ===")
            print(result.formattedOutput())
        } catch {
            print("Analysis error: \(error)")
        }
    }
}

// MARK: - Batch Mode

func runBatchMode(inputFile: String?, batchFile: String, outputFile: String?) {
    // Parse batch records
    let records = try! BatchProcessor.parseBatchFile(at: batchFile)
    
    // Get input file (used as the source for all batch records)
    let inputPath = promptForFile(name: "input", defaultPath: inputFile)
    let inputContent = try! String(contentsOfFile: inputPath, encoding: .utf8)
    let sequence = try! SequenceParser.parse(content: inputContent)
    
    // Load genome model
    var genome = GenomeModel()
    do {
        try genome.load(from: "genome.dat")
    } catch {
        print("Warning: Could not load genome.dat: \(error)")
    }
    
    // Process each batch record
    for (index, record) in records.enumerated() {
        print("Batch record \(index + 1)/\(records.count): start=\(record.start), end=\(record.end), reverse=\(record.reverse)")
        
        // Extract sequence for this record
        let extracted = try! SequenceAnalyzer.extractSequence(from: sequence, start: record.start, end: record.end)
        let finalSequence = record.reverse ? reverseComplement(of: extracted) : extracted
        
        // Run analysis
        if !record.reverse && record.start > 0 && record.end > 0 {
            print("Start Position: \(record.start)\tEnd Position: \(record.end)\n")
        } else if record.reverse && record.start > 0 && record.end > 0 {
            print("Start Position: \(record.end)\tEnd Position: \(record.start)\n")
        }
        
        do {
            let result = try SequenceAnalyzer.analyze(sequence: finalSequence, genome: genome)
            print(result.formattedOutput())
        } catch {
            print("Analysis error: \(error)")
        }
    }
}

// MARK: - File Prompts

func promptForFile(name: String, defaultPath: String?) -> String {
    if let path = defaultPath, FileManager.default.fileExists(atPath: path) {
        return path
    }
    
    // Try to use default path from arguments
    if let path = defaultPath {
        return path
    }
    
    // Interactive prompt (skip in non-interactive mode)
    print("Enter name of file to read from: ", terminator: "")
    if let input = readLine() {
        let trimmed = input.trimmingCharacters(in: .whitespaces)
        if FileManager.default.fileExists(atPath: trimmed) {
            return trimmed
        }
    }
    
    // Fallback: use current directory
    return "."
}

func promptForOutputFile(name: String?) -> String {
    if let path = name, !FileManager.default.fileExists(atPath: path) {
        // Create it if it doesn't exist
        return path
    }
    return name ?? "output.txt"
}

// MARK: - Entry Point

main()
