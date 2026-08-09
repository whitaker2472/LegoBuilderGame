import SwiftUI

struct LegoBlock: Identifiable, Hashable {
    let id = UUID()
    let color: Color
    let size: CGSize
    var position: CGPoint
    var isLocked: Bool = false
    
    static func ==(lhs: LegoBlock, rhs: LegoBlock) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

struct GameLevel {
    let name: String
    let targetShape: [CGPoint]
    let maxBlocks: Int
}

struct LegoBuilderGameView: View {
    @State private var blocks: [LegoBlock] = []
    @State private var currentLevel: Int = 0
    @State private var isDragging: Bool = false
    @State private var draggedBlock: LegoBlock?
    @State private var dragOffset: CGSize = .zero
    
    let colors: [Color] = [.red, .orange, .yellow, .green, .blue, .purple, .brown]
    let levels: [GameLevel] = [
        GameLevel(name: "Basic Bridge", targetShape: [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 0), CGPoint(x: 2, y: 0), CGPoint(x: 0, y: 1), CGPoint(x: 2, y: 1)], maxBlocks: 10),
        GameLevel(name: "Simple House", targetShape: [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 0), CGPoint(x: 2, y: 0), CGPoint(x: 0, y: 1), CGPoint(x: 2, y: 1), CGPoint(x: 1, y: 2)], maxBlocks: 15),
        GameLevel(name: "Tower Base", targetShape: [CGPoint(x: 1, y: 0), CGPoint(x: 0, y: 1), CGPoint(x: 1, y: 1), CGPoint(x: 2, y: 1), CGPoint(x: 1, y: 2)], maxBlocks: 12)
    ]
    
    var targetPositions: [CGPoint] {
        let level = levels[currentLevel]
        return level.targetShape.map { CGPoint(x: $0.x * 50 + 100, y: $0.y * 50 + 100) }
    }
    
    var body: some View {
        VStack {
            HStack {
                Button(action: resetGame) {
                    Text("🔄 Reset")
                }
                Spacer()
                Text("Level: \(levels[currentLevel].name)")
                Spacer()
                Button(action: nextLevel) {
                    Text("Next ➡️")
                }
            }
            .padding()
            
            Text("Blocks: \(blocks.count) / \(levels[currentLevel].maxBlocks)")
            
            GeometryReader { geometry in
                ZStack {
                    // Grid background
                    GridContainer()
                    
                    // Target positions (ghost blocks)
                    ForEach(targetPositions, id: \.self) { pos in
                        BlockView(color: .gray.opacity(0.3), size: CGSize(width: 40, height: 20))
                            .position(pos)
                    }
                    
                    // Player blocks
                    ForEach(blocks) { block in
                        BlockView(color: block.color, size: block.size)
                            .position(block.position)
                            .gesture(
                                DragGesture()
                                    .onBegan { _ in
                                        if !block.isLocked {
                                            isDragging = true
                                            draggedBlock = block
                                        }
                                    }
                                    .onChanged { value in
                                        if let blockId = draggedBlock?.id,
                                           let index = blocks.firstIndex(where: { $0.id == blockId }) {
                                            blocks[index].position = value.location
                                        }
                                    }
                                    .onEnded { _ in
                                        isDragging = false
                                        draggedBlock = nil
                                        snapBlocksToGrid()
                                    }
                            )
                    }
                }
            }
            .frame(width: 600, height: 400)
            .background(Color.white)
            .cornerRadius(10)
            .shadow(color: .gray, radius: 5, x: 2, y: 2)
            
            HStack {
                ColorPicker("Select Color", selection: $currentColor)
                    .labelsHidden()
                
                Button(action: addRandomBlock) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Add Block")
                    }
                }
            }
            .padding(.horizontal)
            
            if isWin() {
                Text("🎉 Level Complete!")
                    .font(.largeTitle)
                    .padding()
                    .transition(.scale)
            }
        }
        .padding()
    }
    
    @State private var currentColor = Color.red
    
    func resetGame() {
        blocks = []
        currentLevel = 0
    }
    
    func nextLevel() {
        currentLevel = (currentLevel + 1) % levels.count
        blocks = []
    }
    
    func addRandomBlock() {
        guard blocks.count < levels[currentLevel].maxBlocks else { return }
        
        let randomColor = colors.randomElement()!
        let randomPosition = CGPoint(
            x: Double.random(in: 100...500),
            y: Double.random(in: 100...300)
        )
        let randomSize = CGSize(width: 40 + Double.random(in: 0...40), height: 20 + Double.random(in: 0...20))
        
        blocks.append(LegoBlock(color: randomColor, size: randomSize, position: randomPosition))
    }
    
    func snapBlocksToGrid() {
        let gridSize = 50.0
        for i in 0..<blocks.count {
            let block = blocks[i]
            let snappedX = round(block.position.x / gridSize) * gridSize
            let snappedY = round(block.position.y / gridSize) * gridSize
            blocks[i].position = CGPoint(x: snappedX, y: snappedY)
        }
    }
    
    func isWin() -> Bool {
        guard !targetPositions.isEmpty else { return false }
        
        let tolerance: Double = 25.0
        let blockCount = blocks.count
        let targetCount = targetPositions.count
        let minCount = min(blockCount, targetCount)
        
        var matchedCount = 0
        var targetPositionsCopy = targetPositions
        
        for block in blocks {
            for i in 0..<targetPositionsCopy.count {
                let target = targetPositionsCopy[i]
                let distance = sqrt(pow(block.position.x - target.x, 2) + pow(block.position.y - target.y, 2))
                if distance <= tolerance {
                    matchedCount += 1
                    targetPositionsCopy.remove(at: i)
                    break
                }
            }
        }
        
        return matchedCount >= minCount && blockCount <= levels[currentLevel].maxBlocks
    }
}

struct GridContainer: View {
    var body: some View {
        let columns = Array(repeating: GridItem(.flexible()), count: 15)
        let rows = Array(repeating: GridItem(.flexible()), count: 10)
        
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("")
                    .frame(width: 20)
                ForEach(0..<14) { col in
                    Text("\(col)")
                        .frame(width: 40)
                }
            }
            
            ForEach(0..<10) { row in
                HStack {
                    Text("\(row)")
                        .frame(width: 20)
                    ForEach(0..<14) { col in
                        Rectangle()
                            .fill(Color.gray.opacity(0.1))
                            .frame(width: 40, height: 40)
                    }
                }
            }
        }
    }
}

struct BlockView: View {
    let color: Color
    let size: CGSize
    
    var body: some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(color)
            .frame(width: size.width, height: size.height)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.black.opacity(0.3), lineWidth: 1)
            )
            .overlay(
                Circle()
                    .fill(color.opacity(0.8))
                    .frame(width: 8, height: 8)
                    .position(x: size.width / 2, y: 8)
            )
    }
}

#Preview {
    LegoBuilderGameView()
}