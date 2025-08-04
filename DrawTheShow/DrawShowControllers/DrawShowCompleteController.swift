import UIKit
import SnapKit

final class DrawShowCompleteController: DrawShowParentController {
    private let completedLevel: DrawShowLevelsEnum
    private let completedStars: Int
    private var winnedCoins = 0
    
    private let drawCompleteFrame = DrawShowImage(.completeFrame)
    private let drawStarsStack = UIStackView()
    private let drawCoinsStack = UIStackView()
    private let drawStarOne = DrawShowImage(.drawStarOff)
    private let drawStarTwo = DrawShowImage(.drawStarOff)
    private let drawStarThree = DrawShowImage(.drawStarOff)
    private var allStarts = [DrawShowImage]()
    private let drawHomeButton = DrawShowButton(.drawHomeButton)
    private let drawNextButton = DrawShowButton(.drawNextButton)
    
    private let drawCoinImage = DrawShowImage(.drawCoin)
    private let drawCoinsLabel = UILabel()
    
    init(completedLevel: DrawShowLevelsEnum, completedStars: Int) {
        self.completedLevel = completedLevel
        self.completedStars = completedStars
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupDrawController()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        drawShowVc()
    }
    
    private func setupDrawController() {
        setupAppearableState()
        onDrawStars(count: completedStars)
        setupDrawElements()
    }
    
    private func setupDrawElements() {
        view.addSubview(drawCompleteFrame)
        view.addSubview(drawStarsStack)
        view.addSubview(drawHomeButton)
        view.addSubview(drawNextButton)
        view.addSubview(drawCoinsStack)
        
        drawStarsStack.addArrangedSubview(drawStarOne)
        drawStarsStack.addArrangedSubview(drawStarTwo)
        drawStarsStack.addArrangedSubview(drawStarThree)
        drawCoinsStack.addArrangedSubview(drawCoinImage)
        drawCoinsStack.addArrangedSubview(drawCoinsLabel)
        
        drawCompleteFrame.setSize(DrawShowScreen.width * 0.85)
        drawStarOne.setSize(DrawShowScreen.width * 0.15)
        drawStarTwo.setSize(DrawShowScreen.width * 0.15)
        drawStarThree.setSize(DrawShowScreen.width * 0.15)
        drawHomeButton.setSize(DrawShowScreen.width * 0.18)
        drawNextButton.setSize(DrawShowScreen.width * 0.18)
        drawCoinImage.setSize(DrawShowScreen.width * 0.13)
        
        drawStarsStack.spacing = DrawShowScreen.width * 0.03
        drawCoinsStack.spacing = DrawShowScreen.width * 0.03
        
        drawHomeButton.addTarget(self, action: #selector(homeDrawTarget), for: .touchUpInside)
        drawNextButton.addTarget(self, action: #selector(nextDrawTarget), for: .touchUpInside)
        
        drawStarOne.layer.shadowRadius = 5
        drawStarOne.layer.shadowOpacity = 1
        drawStarOne.layer.shadowOffset = CGSize(width: 1, height: 1)
        
        drawStarTwo.layer.shadowRadius = 5
        drawStarTwo.layer.shadowOpacity = 1
        drawStarTwo.layer.shadowOffset = CGSize(width: 1, height: 1)
        
        drawStarThree.layer.shadowRadius = 5
        drawStarThree.layer.shadowOpacity = 1
        drawStarThree.layer.shadowOffset = CGSize(width: 1, height: 1)
        
        drawCoinsLabel.text = "\(winnedCoins)"
        drawCoinsLabel.font = UIFont(name: "PlayfairDisplay-Medium", size: DrawShowScreen.width * 0.12)
        drawCoinsLabel.transform = CGAffineTransform(translationX: 0, y: -DrawShowScreen.width * 0.016)
        drawCoinsLabel.textColor = .systemBlue
        drawCoinsLabel.layer.shadowRadius = 1
        drawCoinsLabel.layer.shadowOpacity = 1
        drawCoinsLabel.layer.shadowOffset = CGSize(width: 2, height: 2)
        drawCoinsLabel.layer.shadowColor = UIColor.orange.cgColor
        
        drawCompleteFrame.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        drawStarsStack.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview()
        }
        
        drawHomeButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview().offset(-DrawShowScreen.width * 0.12)
            make.centerY.equalToSuperview().offset(DrawShowScreen.width * 0.4)
        }
        
        drawNextButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview().offset(DrawShowScreen.width * 0.12)
            make.centerY.equalTo(drawHomeButton)
        }
        
        drawCoinsStack.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(DrawShowScreen.width * 0.2)
        }
    }
    
    @objc private func homeDrawTarget() {
        closeDrawAppearableView(with: .menu)
    }
    
    @objc private func nextDrawTarget() {
        closeDrawAppearableView(with: .nextLevel)
    }
    
    private func onDrawStars(count onStars: Int) {
        allStarts.append(drawStarOne)
        allStarts.append(drawStarTwo)
        allStarts.append(drawStarThree)
        
        if !DrawShowDefaults.drawOpenLevels.contains(completedLevel.rawValue + 1) {
            DrawShowDefaults.drawOpenLevels.append(completedLevel.rawValue + 1)
        }
                
        guard onStars >= 0, onStars <= 3 else { return }
        
        for i in 0..<onStars {
            allStarts[i].image = .drawStarOn
        }
        
        if onStars > DrawShowDefaults.starsForLevels[completedLevel.rawValue] {
            let difference = onStars - DrawShowDefaults.starsForLevels[completedLevel.rawValue]
            DrawShowDefaults.starsForLevels[completedLevel.rawValue] = onStars
            winnedCoins = 10 * difference
            DrawShowDefaults.drawBalance += winnedCoins
        }
    }
}

