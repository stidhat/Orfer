// ContentView.swift

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = AnalysisViewModel()
    
    var body: some View {
        NavigationSplitView {
            sidebarView
        } detail: {
            detailView
        }
        .sheet(isPresented: $viewModel.showFilePicker) {
            FilePickerView { url in
                viewModel.handleSelectedFile(url)
            }
        }
        .sheet(isPresented: $viewModel.showBatchPicker) {
            FilePickerView { url in
                viewModel.handleSelectedBatchFile(url)
            }
        }
        .task {
            AppActions.shared.openFile = { viewModel.openFile() }
            AppActions.shared.openBatchFile = { viewModel.openBatchFile() }
            AppActions.shared.analyzeAll = { viewModel.analyzeAll() }
            AppActions.shared.clearResults = { viewModel.clearResults() }
        }
    }
    
    // MARK: - Sidebar
    
    private var sidebarView: some View {
        List {
            Section("Input Files") {
                ForEach(viewModel.inputFiles, id: \.self) { file in
                    Button(action: { viewModel.loadFile(file) }) {
                        Label(file, systemImage: "doc.text")
                    }
                    .buttonStyle(.plain)
                }
            }
            
            Section("Batch Records") {
                ForEach(viewModel.batchRecords.indices, id: \.self) { index in
                    batchRecordRow(index: index)
                }
            }
            
            if !viewModel.analysisResults.isEmpty {
                Section("Results") {
                    ForEach(viewModel.analysisResults.indices, id: \.self) { index in
                        resultRow(index: index)
                    }
                }
            }
        }
    }
    
    private func batchRecordRow(index: Int) -> some View {
        let record = viewModel.batchRecords[index]
        return HStack {
            Text("Record \(index + 1)")
            Spacer()
            Text("(\(record.start) - \(record.end))")
            if record.reverse {
                Image(systemName: "arrow.left.arrow.right")
            }
        }
        .font(.caption)
    }
    
    private func resultRow(index: Int) -> some View {
        Button(action: { viewModel.selectedResultIndex = index }) {
            HStack {
                let result = viewModel.analysisResults[index]
                Image(systemName: result.isCoding ? "checkmark.circle.fill" : "xmark.circle.fill")
                Text("Result \(index + 1)")
                Spacer()
                Text(String(format: "θ=%.4f", result.cosTheta))
                    .monospacedDigit()
            }
        }
        .buttonStyle(.plain)
        .foregroundStyle(viewModel.selectedResultIndex == index ? Color.accentColor : Color.primary)
    }
    
    // MARK: - Detail
    
    private var detailView: some View {
        Group {
            if viewModel.selectedResult != nil {
                ResultDetailView(result: viewModel.selectedResult!)
            } else if let sequence = viewModel.currentSequence {
                SequenceView(sequence: sequence, fileFormat: viewModel.currentFormat)
            } else {
                PlaceholderView()
            }
        }
    }
}
