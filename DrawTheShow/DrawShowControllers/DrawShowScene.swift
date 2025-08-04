import SpriteKit

final class DrawShowScene: SKScene {
    internal weak var drawGameVc: DrawShowGameController?
    private var drawLevel :DrawShowLevelsEnum = .drawLevelOne
    
    private let drawBackground = DrawSceneBackgroundNode()
    private var currentLine = SKShapeNode()
    private var lineDrawInProcess = false
    private var roundIsDone = false
    private var startProcessPinBall: DrawShowPinBall?
    
    private(set) var countOfTryes = 3
    
    private var shadowLineArray = [SKShapeNode]()
    private var connectionLineArray = [SKShapeNode]()
    
    private let drawCancel = SKAction.playSoundFileNamed("drawCancel", waitForCompletion: false)
    private let drawPinSound = SKAction.playSoundFileNamed("drawPinSound", waitForCompletion: false)
    private let drawWinSound = SKAction.playSoundFileNamed("drawWinSound", waitForCompletion: false)

    override init() {
        super.init(size: DrawShowScreen.size)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func didMove(to view: SKView) {
        super.didMove(to: view)
        drawSceneSetup()
        drawGameSetup()
    }
    
    private func drawSceneSetup() {
        drawLevel = drawGameVc?.currentDrawLevel ?? .drawLevelOne
        
        addChild(drawBackground)
        drawBackground.position = CGPoint(x: frame.midX, y: frame.midY)
    }
    
    private func connectTwoPinBalls(_ firstBall: DrawShowPinBall, _ secondBall: DrawShowPinBall) {
        let path = CGMutablePath()
        path.move(to: firstBall.position)
        path.addLine(to: secondBall.position)
        let shadowLine = SKShapeNode(path: path)
        shadowLine.strokeColor = .lightGray.withAlphaComponent(0.7)
        shadowLine.lineWidth = 20
        shadowLine.zPosition = 1
        shadowLine.name = "connectionLine"
        addChild(shadowLine)
        firstBall.connectNewDrawBall(secondBall)
        secondBall.connectNewDrawBall(firstBall)
        shadowLineArray.append(shadowLine)
    }
    
    private func checkingOfLevelCompletion() {
        if shadowLineArray.count == connectionLineArray.count {
            roundIsDone = true
            lineDrawInProcess = false
            drawGameVc?.drawLevelCompleted()
            if self.contains(currentLine) {
                currentLine.removeFromParent()
            }
            if DrawShowDefaults.isSoundEnabled {
                run(drawWinSound)
            }
        }
    }
    
    private func drawLine(from ball: DrawShowPinBall?, to end: CGPoint) {
        if self.contains(currentLine) {
            currentLine.removeFromParent()
        }
        guard let ball else { return }
        let path = CGMutablePath()
        path.move(to: ball.position)
        path.addLine(to: end)

        currentLine = SKShapeNode(path: path)
        currentLine.strokeColor = DrawShowModelsEnum.selected()?.color ?? .white
        
        currentLine.lineWidth = 20
        currentLine.zPosition = 2
        
        addChild(currentLine)
    }
    
    private func connectionLine(_ firstBall: DrawShowPinBall, _ secondBall: DrawShowPinBall?) {
        let path = CGMutablePath()
        path.move(to: firstBall.position)
        guard let secondBall else { return }
        path.addLine(to: secondBall.position)

        let connectionLine = SKShapeNode(path: path)
        connectionLine.strokeColor = DrawShowModelsEnum.selected()?.color ?? .white
        connectionLine.lineWidth = 20
        connectionLine.zPosition = 2
        connectionLine.name = "connectionLine"
        addChild(connectionLine)
        connectionLineArray.append(connectionLine)
        checkingOfLevelCompletion()
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let location = touches.first?.location(in: self) else { return }
        if let touchetPinBall = nodes(at: location).first as? DrawShowPinBall {
            startProcessPinBall = touchetPinBall
            lineDrawInProcess = true
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let movedLocation = touches.first?.location(in: self), lineDrawInProcess else { return }
        
        drawLine(from: startProcessPinBall, to: movedLocation)
        
        if let newTouchedBall = nodes(at: movedLocation).compactMap({ $0 as? DrawShowPinBall }).first {
            if newTouchedBall.pinnedDrawBallsByShadow.contains(where: { $0 == startProcessPinBall }) {
                drawPinSoundPlay()
                self.connectionLine(newTouchedBall, self.startProcessPinBall)
                newTouchedBall.pinnedDrawBallsByShadow.removeAll(where: { $0 == startProcessPinBall })
                self.startProcessPinBall?.pinnedDrawBallsByShadow.removeAll(where: { $0 == newTouchedBall })
                startProcessPinBall = newTouchedBall
            }
        }
    }
    
    private func drawPinSoundPlay() {
        if DrawShowDefaults.isSoundEnabled {
            run(drawPinSound)
        }
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard lineDrawInProcess else { return }
        countOfTryes -= 1
        removeAllLevelElements()
        
        if !roundIsDone {
            drawReloadSoundPlay()
            drawGameSetup()
        }
    }
    
    private func drawReloadSoundPlay() {
        if DrawShowDefaults.isSoundEnabled {
            run(drawCancel)
        }
    }
    
    private func removeAllLevelElements() {
        if self.contains(currentLine) {
            currentLine.removeFromParent()
        }
        enumerateChildNodes(withName: "drawShowPinBall") { ball, _ in
            ball.removeFromParent()
        }
        
        enumerateChildNodes(withName: "connectionLine") { line, _ in
            line.removeFromParent()
        }
        shadowLineArray.removeAll()
        connectionLineArray.removeAll()
        lineDrawInProcess = false
    }
    
    private func drawGameSetup() {
        switch drawLevel {
            case .drawLevelOne:
                drawShowLevelOne()
            case .drawLevelTwo:
                drawShowLevelTwo()
            case .drawLevelThree:
                drawShowLevelThree()
            case .drawLevelFour:
                drawShowLevelFour()
            case .drawLevelFive:
                drawShowLevelFIve()
            case .drawLevelSix:
                drawShowLevelSix()
            case .drawLevelSeven:
                drawShowLevelSeven()
            case .drawLevelEight:
                drawShowLevelEight()
            case .drawLevelNine:
                drawShowLevelNine()
            default:
                drawShowLevelTen()
        }
    }
}

extension DrawShowScene {
    private func drawShowLevelOne() {
        let ballOne = DrawShowPinBall()
        ballOne.position = CGPoint(x: frame.maxX * 0.3, y: frame.maxY * 0.7)
        addChild(ballOne)
        
        let ballTwo = DrawShowPinBall()
        ballTwo.position = CGPoint(x: frame.maxX * 0.7, y: frame.maxY * 0.7)
        addChild(ballTwo)
        
        let ballThree = DrawShowPinBall()
        ballThree.position = CGPoint(x: frame.maxX * 0.7, y: frame.maxY * 0.3)
        addChild(ballThree)
        
        let ballFour = DrawShowPinBall()
        ballFour.position = CGPoint(x: frame.maxX * 0.3, y: frame.maxY * 0.3)
        addChild(ballFour)
        
        connectTwoPinBalls(ballOne, ballTwo)
        connectTwoPinBalls(ballTwo, ballThree)
        connectTwoPinBalls(ballThree, ballFour)
        connectTwoPinBalls(ballFour, ballOne)
    }
    
    private func drawShowLevelTwo() {
        let ballOne = DrawShowPinBall()
        ballOne.position = CGPoint(x: frame.maxX * 0.3, y: frame.maxY * 0.7)
        addChild(ballOne)
        
        let ballTwo = DrawShowPinBall()
        ballTwo.position = CGPoint(x: frame.maxX * 0.7, y: frame.maxY * 0.7)
        addChild(ballTwo)
        
        let ballThree = DrawShowPinBall()
        ballThree.position = CGPoint(x: frame.maxX * 0.7, y: frame.maxY * 0.3)
        addChild(ballThree)
        
        let ballFour = DrawShowPinBall()
        ballFour.position = CGPoint(x: frame.maxX * 0.3, y: frame.maxY * 0.3)
        addChild(ballFour)
                
        connectTwoPinBalls(ballOne, ballTwo)
        connectTwoPinBalls(ballTwo, ballThree)
        connectTwoPinBalls(ballThree, ballFour)
        connectTwoPinBalls(ballFour, ballOne)
        connectTwoPinBalls(ballTwo, ballFour)
    }
    
    private func drawShowLevelThree() {
        let ballOne = DrawShowPinBall()
        ballOne.position = CGPoint(x: frame.maxX * 0.3, y: frame.maxY * 0.7)
        addChild(ballOne)
        
        let ballTwo = DrawShowPinBall()
        ballTwo.position = CGPoint(x: frame.maxX * 0.7, y: frame.maxY * 0.7)
        addChild(ballTwo)
        
        let ballThree = DrawShowPinBall()
        ballThree.position = CGPoint(x: frame.maxX * 0.7, y: frame.maxY * 0.3)
        addChild(ballThree)
        
        let ballFour = DrawShowPinBall()
        ballFour.position = CGPoint(x: frame.maxX * 0.3, y: frame.maxY * 0.3)
        addChild(ballFour)
                
        connectTwoPinBalls(ballTwo, ballThree)
        connectTwoPinBalls(ballThree, ballFour)
        connectTwoPinBalls(ballFour, ballOne)
        connectTwoPinBalls(ballTwo, ballFour)
        connectTwoPinBalls(ballOne, ballThree)
    }
    
    private func drawShowLevelFour() {
        let ballOne = DrawShowPinBall()
        ballOne.position = CGPoint(x: frame.maxX * 0.5, y: frame.maxY * 0.7)
        addChild(ballOne)
        
        let ballTwo = DrawShowPinBall()
        ballTwo.position = CGPoint(x: frame.maxX * 0.1, y: frame.maxY * 0.57)
        addChild(ballTwo)
        
        let ballThree = DrawShowPinBall()
        ballThree.position = CGPoint(x: frame.maxX * 0.9, y: frame.maxY * 0.57)
        addChild(ballThree)
        
        let ballFour = DrawShowPinBall()
        ballFour.position = CGPoint(x: frame.maxX * 0.25, y: frame.maxY * 0.3)
        addChild(ballFour)
        
        let ballFive = DrawShowPinBall()
        ballFive.position = CGPoint(x: frame.maxX * 0.75, y: frame.maxY * 0.3)
        addChild(ballFive)
                
        connectTwoPinBalls(ballOne, ballFour)
        connectTwoPinBalls(ballOne, ballFive)
        connectTwoPinBalls(ballFive, ballTwo)
        connectTwoPinBalls(ballTwo, ballThree)
        connectTwoPinBalls(ballThree, ballFour)
    }
    
    private func drawShowLevelFIve() {
        let ballOne = DrawShowPinBall()
        ballOne.position = CGPoint(x: frame.maxX * 0.5, y: frame.maxY * 0.8)
        addChild(ballOne)
        
        let ballTwo = DrawShowPinBall()
        ballTwo.position = CGPoint(x: frame.maxX * 0.2, y: frame.maxY * 0.65)
        addChild(ballTwo)
        
        let ballThree = DrawShowPinBall()
        ballThree.position = CGPoint(x: frame.maxX * 0.8, y: frame.maxY * 0.65)
        addChild(ballThree)
        
        let ballFour = DrawShowPinBall()
        ballFour.position = CGPoint(x: frame.maxX * 0.2, y: frame.maxY * 0.35)
        addChild(ballFour)
        
        let ballFive = DrawShowPinBall()
        ballFive.position = CGPoint(x: frame.maxX * 0.8, y: frame.maxY * 0.35)
        addChild(ballFive)
                
        connectTwoPinBalls(ballOne, ballTwo)
        connectTwoPinBalls(ballTwo, ballThree)
        connectTwoPinBalls(ballThree, ballOne)
        
        connectTwoPinBalls(ballTwo, ballFour)
        connectTwoPinBalls(ballFour, ballFive)
        connectTwoPinBalls(ballFive, ballThree)
        
        connectTwoPinBalls(ballTwo, ballFive)
        connectTwoPinBalls(ballThree, ballFour)
    }
    
    private func drawShowLevelSix() {
        let ballOne = DrawShowPinBall()
        ballOne.position = CGPoint(x: frame.maxX * 0.5, y: frame.maxY * 0.8)
        addChild(ballOne)
        
        let ballTwo = DrawShowPinBall()
        ballTwo.position = CGPoint(x: frame.maxX * 0.1, y: frame.maxY * 0.55)
        addChild(ballTwo)
        
        let ballThree = DrawShowPinBall()
        ballThree.position = CGPoint(x: frame.maxX * 0.9, y: frame.maxY * 0.55)
        addChild(ballThree)
        
        let ballFour = DrawShowPinBall()
        ballFour.position = CGPoint(x: frame.maxX * 0.25, y: frame.maxY * 0.3)
        addChild(ballFour)
        
        let ballFive = DrawShowPinBall()
        ballFive.position = CGPoint(x: frame.maxX * 0.75, y: frame.maxY * 0.3)
        addChild(ballFive)
                
        connectTwoPinBalls(ballOne, ballFour)
        connectTwoPinBalls(ballOne, ballFive)
        connectTwoPinBalls(ballFour, ballFive)
        
        connectTwoPinBalls(ballTwo, ballFive)
        connectTwoPinBalls(ballTwo, ballFour)
        
        connectTwoPinBalls(ballThree, ballFour)
        connectTwoPinBalls(ballThree, ballFive)
    }
    
    private func drawShowLevelSeven() {
        let ballOne = DrawShowPinBall()
        ballOne.position = CGPoint(x: frame.maxX * 0.1, y: frame.maxY * 0.65)
        addChild(ballOne)
        
        let ballTwo = DrawShowPinBall()
        ballTwo.position = CGPoint(x: frame.maxX * 0.5, y: frame.maxY * 0.65)
        addChild(ballTwo)
        
        let ballThree = DrawShowPinBall()
        ballThree.position = CGPoint(x: frame.maxX * 0.9, y: frame.maxY * 0.65)
        addChild(ballThree)
        
        let ballFour = DrawShowPinBall()
        ballFour.position = CGPoint(x: frame.maxX * 0.1, y: frame.maxY * 0.35)
        addChild(ballFour)
        
        let ballFive = DrawShowPinBall()
        ballFive.position = CGPoint(x: frame.maxX * 0.5, y: frame.maxY * 0.35)
        addChild(ballFive)
        
        let ballSix = DrawShowPinBall()
        ballSix.position = CGPoint(x: frame.maxX * 0.9, y: frame.maxY * 0.35)
        addChild(ballSix)
                
        connectTwoPinBalls(ballOne, ballTwo)
        connectTwoPinBalls(ballTwo, ballFive)
        connectTwoPinBalls(ballFive, ballSix)
        connectTwoPinBalls(ballSix, ballThree)
        connectTwoPinBalls(ballThree, ballFour)
        connectTwoPinBalls(ballFour, ballOne)
        connectTwoPinBalls(ballOne, ballSix)
    }
    
    private func drawShowLevelEight() {
        let ballOne = DrawShowPinBall()
        ballOne.position = CGPoint(x: frame.maxX * 0.1, y: frame.maxY * 0.65)
        addChild(ballOne)
        
        let ballTwo = DrawShowPinBall()
        ballTwo.position = CGPoint(x: frame.maxX * 0.5, y: frame.maxY * 0.65)
        addChild(ballTwo)
        
        let ballThree = DrawShowPinBall()
        ballThree.position = CGPoint(x: frame.maxX * 0.9, y: frame.maxY * 0.65)
        addChild(ballThree)
        
        let ballFour = DrawShowPinBall()
        ballFour.position = CGPoint(x: frame.maxX * 0.1, y: frame.maxY * 0.35)
        addChild(ballFour)
        
        let ballFive = DrawShowPinBall()
        ballFive.position = CGPoint(x: frame.maxX * 0.5, y: frame.maxY * 0.35)
        addChild(ballFive)
        
        let ballSix = DrawShowPinBall()
        ballSix.position = CGPoint(x: frame.maxX * 0.9, y: frame.maxY * 0.35)
        addChild(ballSix)
                
        connectTwoPinBalls(ballOne, ballTwo)
        connectTwoPinBalls(ballTwo, ballThree)
        connectTwoPinBalls(ballThree, ballSix)
        connectTwoPinBalls(ballSix, ballFive)
        connectTwoPinBalls(ballFive, ballFour)
        connectTwoPinBalls(ballFour, ballOne)
        connectTwoPinBalls(ballOne, ballSix)
        connectTwoPinBalls(ballFive, ballThree)
    }
    
    private func drawShowLevelNine() {
        let ballOne = DrawShowPinBall()
        ballOne.position = CGPoint(x: frame.maxX * 0.1, y: frame.maxY * 0.65)
        addChild(ballOne)
        
        let ballTwo = DrawShowPinBall()
        ballTwo.position = CGPoint(x: frame.maxX * 0.5, y: frame.maxY * 0.65)
        addChild(ballTwo)
        
        let ballThree = DrawShowPinBall()
        ballThree.position = CGPoint(x: frame.maxX * 0.9, y: frame.maxY * 0.65)
        addChild(ballThree)
        
        let ballFour = DrawShowPinBall()
        ballFour.position = CGPoint(x: frame.maxX * 0.1, y: frame.maxY * 0.35)
        addChild(ballFour)
        
        let ballFive = DrawShowPinBall()
        ballFive.position = CGPoint(x: frame.maxX * 0.5, y: frame.maxY * 0.35)
        addChild(ballFive)
        
        let ballSix = DrawShowPinBall()
        ballSix.position = CGPoint(x: frame.maxX * 0.9, y: frame.maxY * 0.35)
        addChild(ballSix)
                
        connectTwoPinBalls(ballOne, ballTwo)
        connectTwoPinBalls(ballTwo, ballThree)
        connectTwoPinBalls(ballThree, ballSix)
        connectTwoPinBalls(ballSix, ballFive)
        connectTwoPinBalls(ballFive, ballFour)
        connectTwoPinBalls(ballFour, ballOne)
        connectTwoPinBalls(ballOne, ballSix)
        connectTwoPinBalls(ballFive, ballThree)
        connectTwoPinBalls(ballFive, ballTwo)
    }
    
    private func drawShowLevelTen() {
        let ballOne = DrawShowPinBall()
        ballOne.position = CGPoint(x: frame.maxX * 0.1, y: frame.maxY * 0.65)
        addChild(ballOne)
        
        let ballTwo = DrawShowPinBall()
        ballTwo.position = CGPoint(x: frame.maxX * 0.5, y: frame.maxY * 0.65)
        addChild(ballTwo)
        
        let ballThree = DrawShowPinBall()
        ballThree.position = CGPoint(x: frame.maxX * 0.9, y: frame.maxY * 0.65)
        addChild(ballThree)
        
        let ballFour = DrawShowPinBall()
        ballFour.position = CGPoint(x: frame.maxX * 0.1, y: frame.maxY * 0.35)
        addChild(ballFour)
        
        let ballFive = DrawShowPinBall()
        ballFive.position = CGPoint(x: frame.maxX * 0.5, y: frame.maxY * 0.35)
        addChild(ballFive)
        
        let ballSix = DrawShowPinBall()
        ballSix.position = CGPoint(x: frame.maxX * 0.9, y: frame.maxY * 0.35)
        addChild(ballSix)
                
        connectTwoPinBalls(ballOne, ballTwo)
        connectTwoPinBalls(ballTwo, ballThree)
        connectTwoPinBalls(ballSix, ballFive)
        connectTwoPinBalls(ballFive, ballFour)
        connectTwoPinBalls(ballOne, ballSix)
        connectTwoPinBalls(ballFive, ballThree)
        connectTwoPinBalls(ballFive, ballTwo)
    }
}

final class DrawSceneBackgroundNode: SKSpriteNode {
    override init(texture: SKTexture?, color: UIColor, size: CGSize) {
        let drawTexture = SKTexture(image: .drawShowSceneBackground)
        let drawSize = drawTexture.getSize(width: DrawShowScreen.width * 1.004)
        super.init(texture: drawTexture, color: .clear, size: drawSize)
        self.zPosition = -1
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class DrawShowPinBall: SKSpriteNode {
    var pinnedDrawBallsByShadow = [DrawShowPinBall]()
    
    override init(texture: SKTexture?, color: UIColor, size: CGSize) {
        let selectedModel = DrawShowModelsEnum.selected() ?? .drawModelOne
        let drawBallTexture = SKTexture(image: selectedModel.image)
        let size = drawBallTexture.getSize(width: DrawShowScreen.width * 0.14)
        super.init(texture: drawBallTexture, color: .clear, size: size)
        self.zPosition = 2
        self.name = "drawShowPinBall"
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func connectNewDrawBall(_ ball: DrawShowPinBall) {
        pinnedDrawBallsByShadow.append(ball)
    }
}

extension SKTexture {
    func getSize(width: CGFloat) -> CGSize {
        let aspectRation = self.size().width / self.size().height
        let height: CGFloat = width / aspectRation
        return CGSize(width: width, height: height)
    }
}
