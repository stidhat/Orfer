// OrferGUIApp.swift

import SwiftUI

// MARK: - App Actions Bridge

/// A shared bridge that lets AppKit menu bar actions call SwiftUI view model methods.
final class AppActions {
    static let shared = AppActions()
    var openFile: (() -> Void)?
    var openBatchFile: (() -> Void)?
    var analyzeAll: (() -> Void)?
    var clearResults: (() -> Void)?
}

// MARK: - Menu Bar Delegate

/// NSApplicationDelegate that builds the application menu bar.
//final class MenuBarDelegate: NSObject, NSApplicationDelegate {
//    func applicationDidFinishLaunching(_ notification: Notification) {
//        let mainMenu = NSMenu()
//        
//        // File menu
//        let fileMenu = NSMenu(title: "File")
//        let openItem = NSMenuItem(title: "Open File…", action: #selector(openFile(_:)), keyEquivalent: "o")
//        openItem.keyEquivalentModifierMask = .command
//        fileMenu.addItem(openItem)
//        
//        let openBatchItem = NSMenuItem(title: "Open Batch File…", action: #selector(openBatchFile(_:)), keyEquivalent: "b")
//        openBatchItem.keyEquivalentModifierMask = [.command, .option]
//        fileMenu.addItem(openBatchItem)
//        
//        fileMenu.addItem(NSMenuItem.separator())
//        
//        let fileMenuItem = mainMenu.addItem(withTitle: "File", action: nil, keyEquivalent: "")
//        fileMenuItem.submenu = fileMenu
//        
//        // Edit menu
//        let editMenu = NSMenu(title: "Edit")
//        let analyzeItem = NSMenuItem(title: "Analyze All", action: #selector(analyzeAll(_:)), keyEquivalent: "r")
//        analyzeItem.keyEquivalentModifierMask = .command
//        editMenu.addItem(analyzeItem)
//        
//        let clearItem = NSMenuItem(title: "Clear Results", action: #selector(clearResults(_:)), keyEquivalent: "")
//        editMenu.addItem(clearItem)
//        
//        let editMenuItem = mainMenu.addItem(withTitle: "Edit", action: nil, keyEquivalent: "")
//        editMenuItem.submenu = editMenu
//        
//        NSApplication.shared.mainMenu = mainMenu
//    }
//    
//    @objc func openFile(_ sender: Any) {
//        AppActions.shared.openFile?()
//    }
//    
//    @objc func openBatchFile(_ sender: Any) {
//        AppActions.shared.openBatchFile?()
//    }
//    
//    @objc func analyzeAll(_ sender: Any) {
//        AppActions.shared.analyzeAll?()
//    }
//    
//    @objc func clearResults(_ sender: Any) {
//        AppActions.shared.clearResults?()
//    }
//}

@main
struct OrferGUIApp: App {
    //@NSApplicationDelegateAdaptor(MenuBarDelegate.self) private var menuBarDelegate
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .commands{
            CommandMenu("Actions") {
                Button("Open File…") {
                    AppActions.shared.openFile?()
                }
                .keyboardShortcut("o")
                Button("Batch File...") {
                    AppActions.shared.openBatchFile?()
                }
                .keyboardShortcut("b", modifiers: [.option])
            }
        }
    }
}
