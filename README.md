# Lego Builder Game

A cross-platform Lego-themed building game for macOS and iPad.

## Features

- Drag and drop Lego blocks to build structures
- Multiple levels with different challenges
- Snap-to-grid functionality for precise placement
- Color selection for blocks
- Win condition detection when structures match target shapes

## Project Structure

```
LegoBuilderGame/
├── Sources/
│   ├── main.swift
│   └── LegoBuilderGame.swift
├── Package.swift
└── README.md
```

## Building for macOS

```bash
cd /home/dr00dslayer1/LegoBuilderGame
swift build
swift run
```

## Building for iPad/iOS

For iPad, you'll need Xcode installed on a Mac:

1. Open the project in Xcode
2. Select your iPad as the target device
3. Build and run

## Gameplay

- Click "Add Block" to place random Lego blocks
- Drag blocks to reposition them
- Blocks snap to a 50px grid for alignment
- Complete the target shape to win each level
- Use "Next" to advance to the next challenge
- Use "Reset" to start over

## Technical Details

- Built with SwiftUI for cross-platform compatibility
- Uses Swift 5.9 or later
- Requires macOS 12+ or iOS 14+