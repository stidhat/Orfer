// AnalysisViewModel.swift

import SwiftUI
import UniformTypeIdentifiers

@MainActor
class AnalysisViewModel: ObservableObject {
    @Published var inputFiles: [String] = []
    @Published var batchRecords: [BatchRecord] = []
    @Published var analysisResults: [AnalysisResult] = []
    @Published var currentSequence: String? = nil
    @Published var currentFormat: FileFormat = .unknown
    @Published var selectedResultIndex: Int? = nil
    @Published var showFilePicker = false
    @Published var showBatchPicker = false
    
    private var genome = GenomeModel()
    private var currentFilePath: String? = nil
    private var currentBatchPath: String? = nil
    
    var selectedResult: AnalysisResult? {
        guard let index = selectedResultIndex, index < analysisResults.count else {
            return nil
        }
        return analysisResults[index]
    }
    
    // MARK: - File Operations
    
    func openFile() {
        showFilePicker = true
    }
    
    func openBatchFile() {
        showBatchPicker = true
    }
    
    func handleSelectedFile(_ url: URL) {
        currentFilePath = url.path
        inputFiles.append(url.lastPathComponent)
        
        do {
            let content = try String(contentsOf: url, encoding: .utf8)
            let parsedSequence = try SequenceParser.parse(content: content)
            currentSequence = parsedSequence
            currentFormat = SequenceParser.detectFormat(from: content)
            
            // Try to load genome model
            let genomePath = "genome.dat"
            if FileManager.default.fileExists(atPath: genomePath) {
                try genome.load(from: genomePath)
            }
            
            // Auto-analyze
            analyzeSequence(parsedSequence)
        } catch {
            print("Error loading file: \(error)")
        }
    }
    
    func loadFile(_ fileName: String) {
        guard let path = currentFilePath,
              let content = try? String(contentsOfFile: path, encoding: .utf8) else {
            return
        }
        
        do {
            let parsedSequence = try SequenceParser.parse(content: content)
            currentSequence = parsedSequence
            currentFormat = SequenceParser.detectFormat(from: content)
            analyzeSequence(parsedSequence)
        } catch {
            print("Error: \(error)")
        }
    }
    
    func handleSelectedBatchFile(_ url: URL) {
        currentBatchPath = url.path
        
        do {
            let records = try BatchProcessor.parseBatchFile(at: url.path)
            batchRecords = records
            
            // Load input file
            if let inputPath = currentFilePath,
               let content = try? String(contentsOfFile: inputPath, encoding: .utf8) {
                let parsedSequence = try SequenceParser.parse(content: content)
                currentSequence = parsedSequence
            }
        } catch {
            print("Error parsing batch file: \(error)")
        }
    }
    
    func analyzeAll() {
        guard let fullSequence = currentSequence else {
            if batchRecords.isEmpty {
                openFile()
            }
            return
        }
        
        analysisResults.removeAll()
        
        for record in batchRecords {
            do {
                let extracted = try SequenceAnalyzer.extractSequence(
                    from: fullSequence,
                    start: record.start,
                    end: record.end
                )
                let finalSequence = record.reverse
                    ? reverseComplement(of: extracted)
                    : extracted
                
                let result = try SequenceAnalyzer.analyze(sequence: finalSequence, genome: genome)
                analysisResults.append(result)
            } catch {
                print("Analysis error for batch record: \(error)")
            }
        }
        
        // If no batch records, analyze the full sequence
        if batchRecords.isEmpty, let seq = currentSequence {
            analyzeSequence(seq)
        }
    }
    
    func analyzeSequence(_ sequence: String) {
        do {
            let result = try SequenceAnalyzer.analyze(sequence: sequence, genome: genome)
            analysisResults = [result]
            selectedResultIndex = 0
        } catch {
            print("Analysis error: \(error)")
        }
    }
    
    func clearResults() {
        analysisResults.removeAll()
        selectedResultIndex = nil
    }
}
