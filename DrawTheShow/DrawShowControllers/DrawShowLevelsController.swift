import UIKit
import SnapKit

final class DrawShowLevelsController: DrawShowParentController {
    private let drawShowLevelsCollectionView = DrawLevelsCollection()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupDrawController()
    }
    
    private func setupDrawController() {
        addDrawShowBackground()
        addDrawShowCollection()
        addDrawShowBackButton()
        addDrawTitle(.drawLevelsTitle)
    }
    
    private func addDrawShowCollection() {
        view.addSubview(drawShowLevelsCollectionView)
        
        drawShowLevelsCollectionView.dataSource = self
        drawShowLevelsCollectionView.delegate = self

        drawShowLevelsCollectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
}

extension DrawShowLevelsController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        DrawShowLevelsEnum.allCases.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: DrawLevelCell.id, for: indexPath)
        guard let levelCell = cell as? DrawLevelCell else { return cell }
        levelCell.setDraw(level: DrawShowLevelsEnum.allCases[indexPath.row])
        return levelCell
    }
}

extension DrawShowLevelsController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let drawSide = DrawShowScreen.width * 0.28
        return CGSize(width: drawSide, height: drawSide)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let levelCell = collectionView.cellForItem(at: indexPath) as? DrawLevelCell else { return }
        
        if levelCell.drawLevel.isOpen {
            navigationController?.pushViewController(DrawShowGameController(levelCell.drawLevel), animated: true)
        } else {
            titleDrawShake()
        }
    }
}

final class DrawLevelsCollection: UICollectionView {
    override init(frame: CGRect, collectionViewLayout layout: UICollectionViewLayout) {
        let drawLayout = UICollectionViewFlowLayout()
        drawLayout.scrollDirection = .vertical
        super.init(frame: frame, collectionViewLayout: drawLayout)
        register(DrawLevelCell.self, forCellWithReuseIdentifier: DrawLevelCell.id)
        backgroundColor = .clear
        showsVerticalScrollIndicator = false
        contentInset.top = DrawShowScreen.width * 0.26
        contentInset.left = DrawShowScreen.width * 0.025
        contentInset.right = DrawShowScreen.width * 0.025
        contentInset.bottom = DrawShowScreen.width * 0.05
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class DrawLevelCell: UICollectionViewCell {
    static let id = String(describing: DrawLevelCell.self)
    private(set) var drawLevel: DrawShowLevelsEnum = .drawLevelOne
    
    private let drawCellFrame = DrawShowImage(.drawOpenLevel)
    private let drawCellLabel = UILabel()
    private let drawStarsStack = UIStackView()
    
    private let drawStarOne = DrawShowImage(.drawStarOff)
    private let drawStarTwo = DrawShowImage(.drawStarOff)
    private let drawStarThree = DrawShowImage(.drawStarOff)
    private var drawStarsArray: [DrawShowImage] = []
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        drawCellSetup()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func drawCellSetup() {
        contentView.addSubview(drawCellFrame)
        contentView.addSubview(drawCellLabel)
        contentView.addSubview(drawStarsStack)
        
        drawStarsStack.addArrangedSubview(drawStarOne)
        drawStarsStack.addArrangedSubview(drawStarTwo)
        drawStarsStack.addArrangedSubview(drawStarThree)
        
        drawStarOne.setSize(DrawShowScreen.width * 0.05)
        drawStarTwo.setSize(DrawShowScreen.width * 0.05)
        drawStarThree.setSize(DrawShowScreen.width * 0.05)
        
        drawStarsArray.append(drawStarOne)
        drawStarsArray.append(drawStarTwo)
        drawStarsArray.append(drawStarThree)
        
        drawCellLabel.textColor = .white
        drawCellLabel.font = UIFont(name: "PlayfairDisplay-Medium", size: DrawShowScreen.width * 0.14)
        
        drawCellFrame.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        drawCellLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(-DrawShowScreen.width * 0.055)
        }
        
        drawStarsStack.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(DrawShowScreen.width * 0.055)
        }
    }
    
    func setDraw(level: DrawShowLevelsEnum) {
        self.drawLevel = level
        drawCellLabel.text = "\(drawLevel.rawValue + 1)"
        onDrawStars(count: drawLevel.startCount)
        drawCellFrame.image = drawLevel.isOpen ? .drawOpenLevel : .drawClosedLevel
    }
    
    private func onDrawStars(count onStars: Int) {
        guard onStars >= 0, onStars <= 3 else { return }
        
        for i in 0..<onStars {
            drawStarsArray[i].image = .drawStarOn
        }
    }
}
