import UIKit
import SnapKit

final class DrawShowShopController: DrawShowParentController {
    private let drawShopCollection = DrawShopCollection()
    private let drawBalanceElement = DrawShowImage(.drowShopBalanceFrame)
    private let drawBalanceLabel = UILabel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        drawShowSetup()
    }
    
    private func drawShowSetup() {
        addDrawShowBackground()
        addDrawCollection()
        addDrawShowBackButton()
        addDrawTitle(.drowShopTitle)
        addBalanceElements()
    }
    
    private func addBalanceElements() {
        view.addSubview(drawBalanceElement)
        view.addSubview(drawBalanceLabel)
        
        drawBalanceElement.setSize(DrawShowScreen.width * 0.21)
                        
        drawBalanceLabel.textColor = .white
        drawBalanceLabel.font = UIFont(name: "PlayfairDisplay-Medium", size: DrawShowScreen.width * 0.07)
        setBalanceValue()
        
        drawBalanceElement.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.centerY.equalTo(drawShowBackButton)
        }
        
        drawBalanceLabel.snp.makeConstraints { make in
            make.centerX.equalTo(drawBalanceElement)
            make.centerY.equalTo(drawBalanceElement).offset(-DrawShowScreen.width * 0.016)
        }
    }
    
    private func setBalanceValue() {
        drawBalanceLabel.text = "\(DrawShowDefaults.drawBalance)"
    }
    
    private func addDrawCollection() {
        view.addSubview(drawShopCollection)
        
        drawShopCollection.delegate = self
        drawShopCollection.dataSource = self
        
        drawShopCollection.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
}

extension DrawShowShopController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        DrawShowModelsEnum.allCases.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: DrawShopCell.id, for: indexPath)
        guard let shopCell = cell as? DrawShopCell else { return cell }
        shopCell.setDraw(model: DrawShowModelsEnum.allCases[indexPath.row])
        return shopCell
    }
}

extension DrawShowShopController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = DrawShowScreen.width * 0.44
        let height = width * 1.52
        return CGSize(width: width, height: height)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let shopCell = collectionView.cellForItem(at: indexPath) as? DrawShopCell else { return }
        shopCell.drawAction { [weak self] in
            self?.titleDrawShake()
        }
        collectionView.reloadData()
        setBalanceValue()
    }
}


final class DrawShopCollection: UICollectionView {
    override init(frame: CGRect, collectionViewLayout layout: UICollectionViewLayout) {
        let drawLayout = UICollectionViewFlowLayout()
        super.init(frame: frame, collectionViewLayout: drawLayout)
        backgroundColor = .clear
        showsVerticalScrollIndicator = false
        contentInset.top = DrawShowScreen.width * 0.25
        contentInset.left = DrawShowScreen.width * 0.04
        contentInset.right = DrawShowScreen.width * 0.04
        contentInset.bottom = DrawShowScreen.width * 0.05
        register(DrawShopCell.self, forCellWithReuseIdentifier: DrawShopCell.id)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class DrawShopCell: UICollectionViewCell {
    static let id = String(describing: DrawShopCell.self)
    private var drawModel: DrawShowModelsEnum = .drawModelOne
    private let drawCellFrame = DrawShowImage(.drawBuyFrame)
    private let drawModelView = DrawShowImage(.drawModelOne)
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupDrawShopCell()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupDrawShopCell() {
        contentView.addSubview(drawCellFrame)
        contentView.addSubview(drawModelView)
        
        drawCellFrame.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        drawModelView.setSize(DrawShowScreen.width * 0.24)
        
        drawModelView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(-DrawShowScreen.width * 0.115)
        }
    }
    
    func setDraw(model: DrawShowModelsEnum) {
        drawModel = model
        drawModelView.image = model.image
        setDrawState()
    }
    
    private func setDrawState() {
        if drawModel.isBuyed {
            if drawModel.isSelected {
                drawCellFrame.image = .drawSelectedFrame
            } else {
                drawCellFrame.image = .drawSelectFrame
            }
        } else {
            drawCellFrame.image = .drawBuyFrame
        }
    }
    
    func drawAction(handler: @escaping () -> Void) {
        if drawModel.isBuyed {
            drawModel.selectModel()
        } else {
            guard DrawShowDefaults.drawBalance >= 90 else { return handler() }
            drawModel.buyModel()
        }
    }
}

enum DrawShowModelsEnum: Int, CaseIterable {
    case drawModelOne
    case drawModelTwo
    case drawModelThree
    case drawModelFour
    case drawModelFive
    case drawModelSix
    
    var image: UIImage {
        switch self {
            case .drawModelOne:
                    .drawModelOne
            case .drawModelTwo:
                    .drawModelTwo
            case .drawModelThree:
                    .drawModelThree
            case .drawModelFour:
                    .drawModelFour
            case .drawModelFive:
                    .drawModelFive
            case .drawModelSix:
                    .drawModelSix
        }
    }
    
    var color: UIColor {
        switch self {
            case .drawModelOne:
                    .systemPink.withAlphaComponent(0.7)
            case .drawModelTwo:
                    .cyan.withAlphaComponent(0.7)
            case .drawModelThree:
                    .systemGreen.withAlphaComponent(0.7)
            case .drawModelFour:
                    .red.withAlphaComponent(0.7)
            case .drawModelFive:
                    .systemPurple.withAlphaComponent(0.7)
            case .drawModelSix:
                    .systemOrange.withAlphaComponent(0.7)
        }
    }
    
    static func selected() -> DrawShowModelsEnum? {
        DrawShowModelsEnum.allCases.first(where: { $0.isSelected })
    }
    
    var isSelected: Bool {
        DrawShowDefaults.drawSelectedModel == rawValue
    }
    
    var isBuyed: Bool {
        DrawShowDefaults.drawBuyedModels.contains(rawValue)
    }
    
    func buyModel() {
        DrawShowDefaults.drawBalance -= 90
        DrawShowDefaults.drawSelectedModel = rawValue
        DrawShowDefaults.drawBuyedModels.append(rawValue)
    }
    
    func selectModel() {
        DrawShowDefaults.drawSelectedModel = rawValue
    }
}
