// FilePickerView.swift
// Uses NSOpenPanel directly on macOS

import SwiftUI
import UniformTypeIdentifiers
import AppKit

struct FilePickerView: View {
    let onFileSelected: (URL) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        EmptyView()
            .onAppear {
                let panel = NSOpenPanel()
                panel.allowsMultipleSelection = false
                panel.canChooseDirectories = false
                panel.canChooseFiles = true
                
                panel.begin { response in
                    if response == .OK, let url = panel.url {
                        onFileSelected(url)
                    }
                    dismiss()
                }
            }
    }
}
