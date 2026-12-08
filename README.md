# OrferSwift

A modern Swift translation of the **ORFER** (Open Reading Frame) bioinformatics tool, originally written in C for DOS/Windows. This project provides both a command-line tool and a SwiftUI desktop GUI for macOS.

## What is ORFER?

ORFER analyzes DNA sequences to determine whether they are likely **coding** (contain open reading frames) by comparing their nucleotide distribution against a reference genome model using **cosine similarity**.

### The Algorithm

1. **Extract** base characters (A, C, G, T, N) from sequence files
2. **Build** a 4×5 position matrix: 3 codon positions × 5 base types (A, C, G, T, N)
3. **Normalize** both the sequence matrix and a reference genome model
4. **Apply variation** (subtract 1/3 from each element)
5. **Compute cosine similarity** between the varied matrices
   - High similarity → coding sequence
   - Low similarity → non-coding sequence

## Project Structure

```
OrferSwift/
├── CommandLine/                    # Swift Package Manager CLI tool
│   ├── Package.swift
│   ├── Sources/
│   │   ├── OrferLib/              # Core library
│   │   │   ├── Models/
│   │   │   │   ├── Bases.swift           # Nucleotide base enums
│   │   │   │   ├── PositionMatrix.swift  # 4×5 matrix with math ops
│   │   │   │   ├── GenomeModel.swift     # Reference genome loader
│   │   │   │   └── OrferError.swift      # Error types
│   │   │   ├── Analysis/
│   │   │   │   ├── SequenceAnalyzer.swift  # Core analysis engine
│   │   │   │   └── ReverseComplement.swift # Reverse complement
│   │   │   └── Parsing/
│   │   │       ├── SequenceParser.swift    # Multi-format parser
│   │   │       └── BatchProcessor.swift    # Batch file processing
│   │   └── orfer/
│   │       └── main.swift           # CLI entry point
│   ├── genome.dat                   # Default genome model
│   ├── sample.fasta                 # Sample FASTA file
│   └── sample.batch                 # Sample batch file
│
└── OrferGUI/                       # SwiftUI macOS Desktop App
    └── OrferGUI/
        ├── OrferGUIApp.swift        # App entry point
        ├── Views/
        │   ├── ContentView.swift           # Main layout
        │   ├── AnalysisViewModel.swift     # State management
        │   ├── SequenceView.swift          # Sequence display
        │   ├── ResultDetailView.swift      # Analysis results
        │   ├── PlaceholderView.swift       # Empty state
        │   └── FilePickerView.swift        # File import
        └── [Library files copied from CommandLine]
```

## Command-Line Usage

```bash
# Build
cd OrferSwift/CommandLine
swift build -c release

# Run (basic)
swift run orfer <input.fasta>

# With options:
swift run orfer -s 100 -e 500 <input.fasta> <output.txt>
swift run orfer -r <input.fasta>              # Reverse complement
swift run orfer -n <input.fasta>              # No analysis, just extract
swift run orfer -f saved.fasta <input.fasta>  # Save sequence to file
swift run orfer -b batch.batch <input.fasta>  # Batch mode

# Switches:
#   -s #   Start position in sequence (1-based)
#   -e #   End position in sequence
#   -r     Reverse complement before analysis
#   -n     Skip analysis (just extract sequence)
#   -f <f> Save extracted sequence to file
#   -b <f> Batch mode: process from batch file
#   -h     Show help
```

## Building the GUI

### Requirements

- **macOS 14+** (Sonoma)
- **Xcode 15+**

### Open in Xcode

1. Open `OrferSwift/OrferGUI/OrferGUI.xcodeproj` in Xcode
2. Select your scheme (OrferGUI)
3. Click **Run** (⌘R)

### Features

- **Drag-and-drop** or **File > Open** to load DNA sequence files
- **Automatic format detection**: FASTA, GenBank, EMBL, DnaStar, plain text
- **Real-time sequence display** with codon grouping and base composition bars
- **Analysis results** with cosine similarity gauge and matrix table
- **Batch processing** support for analyzing multiple sequence regions
- **Reverse complement** toggle

## Supported File Formats

| Format | Detection | Description |
|--------|-----------|-------------|
| FASTA | `>` header | Standard bioinformatics format |
| GenBank | `ORIGIN` | NCBI GenBank format |
| EMBL | `SQ` line | EMBL nucleotide sequence |
| DnaStar | `^^` | DnaStar/StarCode format |
| DNA Strider | `;` comment | DNA Strider format |
| DM5 | `>` comment | NBRF/DM5 format |
| GCG | `..` header | GCG package format |
| Plain | Default | No headers, raw sequence |

## genome.dat

The `genome.dat` file contains the reference genome model. It has 3 lines (one per codon position) with 4 float values each (A, C, G, T counts), followed by 1 integer.

```
30.0 25.0 35.0 40.0 0
28.0 27.0 33.0 38.0 0
35.0 22.0 38.0 45.0 0
```

Adjust these values to match the organism or organism group you're analyzing.

## Translation Notes

This is a faithful translation of the original C program. Key mappings:

| C | Swift | Notes |
|---|-------|-------|
| `float matrix[4][5]` | `PositionMatrix` | Struct with `counts: [[Double]]` |
| `enum bases { A, C, G, T, N }` | `enum Base: Character` | CaseIterable, raw value based |
| `fgetc()` / `fopen()` | `String(contentsOfFile:)` | Foundation file I/O |
| `getopt()` | Swift `switch` on `CommandLine.arguments` | No external dependency needed |
| `fscanf()` | `Double(parts[col])` | String parsing |
| `malloc()` / `free()` | Swift `String` | Automatic memory management |
| `_stricmp()` | `.caseInsensitiveCompare()` | Case-insensitive comparison |
| `template()` error handler | `throw OrferError` | Swift errors |

## License

The original C code (GETOPT.C) was placed in the **Public Domain** by Daniel J. Barrett.

This Swift translation is provided under the same spirit — free for any purpose.
