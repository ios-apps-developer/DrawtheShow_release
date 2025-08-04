import UIKit
import SnapKit
import SpriteKit

final class DrawShowGameController: DrawShowParentController {
    private(set) var currentDrawLevel: DrawShowLevelsEnum
    private weak var drawScene: DrawShowScene?
    
    private let drawTransitionView = DrawShowBackground()
    private let drawTitleLabel = UILabel()
    private let drawRestartButton = DrawShowButton(.drawShowRestartButton)
    private let drawHomeButton = DrawShowButton(.drawHomeButton)
    
    init(_ currentDrawLevel: DrawShowLevelsEnum) {
        self.currentDrawLevel = currentDrawLevel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        drawFirstSceneConnect()
        addDrawControlButtons()
        addDrawTitleLabel()
        addDrawTransitionView()
    }
    
    private func drawFirstSceneConnect() {
        self.view = SKView(frame: view.frame)
        drawTransitionView.image = .drawShowSceneBackground
        drawSceneSetup()
    }
    
    private func drawSceneSetup() {
        guard let skView = self.view as? SKView else { return }
        let gameScene = DrawShowScene()
        self.drawScene = gameScene
        gameScene.drawGameVc = self
        gameScene.scaleMode = .aspectFill
        skView.ignoresSiblingOrder = true
        skView.presentScene(drawScene)
    }
    
    private func addDrawTransitionView() {
        view.addSubview(drawTransitionView)
        
        drawTransitionView.alpha = 0
        
        drawTransitionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    private func addDrawControlButtons() {
        view.addSubview(drawRestartButton)
        view.addSubview(drawHomeButton)
        
        drawRestartButton.setSize(DrawShowScreen.width * 0.18)
        drawHomeButton.setSize(DrawShowScreen.width * 0.18)
        
        drawRestartButton.addTarget(self, action: #selector(drawRestart), for: .touchUpInside)
        drawHomeButton.addTarget(self, action: #selector(drawBackTarget), for: .touchUpInside)
        
        drawRestartButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(16)
        }
        
        drawHomeButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.centerY.equalTo(drawRestartButton)
        }
    }
    
    private func addDrawTitleLabel() {
        view.addSubview(drawTitleLabel)
        
        drawTitleLabel.text = "Level \(currentDrawLevel.rawValue + 1)"
        drawTitleLabel.font = UIFont(name: "PlayfairDisplay-Medium", size: DrawShowScreen.width * 0.1)
        drawTitleLabel.textColor = .white

        
        drawTitleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalTo(drawRestartButton)
        }
    }
    
    @objc private func drawRestart() {
        UIView.animate(withDuration: 0.4) { [weak self] in
            self?.drawTransitionView.alpha = 1
        } completion: { [weak self] isFinish in
            guard let self, isFinish else { return }
            self.drawSceneSetup()
            self.drawTitleLabel.text = "Level \(currentDrawLevel.rawValue + 1)"
            
            UIView.animate(withDuration: 0.4) {
                self.drawTransitionView.alpha = 0
            }
        }
    }
    
    func drawLevelCompleted() {
        var starsCount = drawScene?.countOfTryes ?? 0
        if starsCount < 0 {
            starsCount = 0
        }
        let drawCompletedVc = DrawShowCompleteController(completedLevel: currentDrawLevel, completedStars: starsCount)
        drawCompletedVc.modalPresentationStyle = .overFullScreen
        drawCompletedVc.drawClosureHandler = { [weak self] type in
            guard let self else { return }
            switch type {
                case .menu:         self.drawBackTarget()
                case .nextLevel:    self.goToNextDrawLevel()
            }
        }
        
        present(drawCompletedVc, animated: false)
    }
    
    private func goToNextDrawLevel() {
        var nextLevelRaw = currentDrawLevel.rawValue + 1
        if nextLevelRaw >= DrawShowLevelsEnum.allCases.count {
            nextLevelRaw = 0
        }
        currentDrawLevel = DrawShowLevelsEnum(rawValue: nextLevelRaw) ?? .drawLevelOne
        
        drawRestart()
    }
}
