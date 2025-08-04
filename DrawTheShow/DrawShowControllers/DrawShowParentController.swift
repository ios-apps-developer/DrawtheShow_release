import UIKit
import SnapKit

class DrawShowParentController: UIViewController {
    private lazy var drawShowBackground = DrawShowBackground()
    private(set) lazy var drawShowBackButton = DrawShowButton(.drawShowBackButton)
    private(set) lazy var drawShowTitle = DrawShowImage(.drawShowInfoTitle)
    private lazy var blurEffectView = UIVisualEffectView()
    
    var drawClosureHandler: ((DrawExitType) -> ())?
    
    override func loadView() {
        super.loadView()
        self.setupDrawNavigationState()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    private func setupDrawNavigationState() {
        navigationController?.isNavigationBarHidden = true
        view.backgroundColor = .black.withAlphaComponent(0.5)
    }
    
    func addDrawShowBackground() {
        view.addSubview(drawShowBackground)
        
        drawShowBackground.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    func addDrawShowBackButton() {
        view.addSubview(drawShowBackButton)
        
        drawShowBackButton.setSize(DrawShowScreen.width * 0.18)
        drawShowBackButton.addTarget(self, action: #selector(drawBackTarget), for: .touchUpInside)
        
        drawShowBackButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(16)
            make.leading.equalToSuperview().offset(16)
        }
    }
    
    func addDrawTitle(_ image: UIImage) {
        view.addSubview(drawShowTitle)
        drawShowTitle.image = image
        
        if view.subviews.contains(drawShowBackButton) {
            drawShowTitle.setSize(DrawShowScreen.width * 0.45)
            
            drawShowTitle.snp.makeConstraints { make in
                make.centerX.equalToSuperview()
                make.centerY.equalTo(drawShowBackButton)
            }
        }
    }
    
    func setupAppearableState() {
        let drawBlurEffect = UIBlurEffect(style: .dark)
        
        blurEffectView = UIVisualEffectView(effect: drawBlurEffect)
        blurEffectView.alpha = 0.5
        blurEffectView.frame = self.view.bounds
        blurEffectView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        
        view.addSubview(blurEffectView)
        view.alpha = 0.0
    }
    
    func drawShowVc() {
        UIView.animate(withDuration: 0.4) { [weak self] in
            self?.view.alpha = 1.0
        }
    }
    
    @objc func drawBackTarget() {
        navigationController?.popToRootViewController(animated: true)
    }
    
    func closeDrawAppearableView(with type: DrawExitType) {
        UIView.animate(withDuration: 0.4) { [weak self] in
            self?.view.alpha = 0
        } completion: { [weak self] isFinish in
            guard let self, isFinish else { return }
            self.dismiss(animated: false)
            self.drawClosureHandler?(type)
        }
    }
    
    func titleDrawShake() {
        guard view.subviews.contains(drawShowTitle) else { return }
        let drawShakeAnim = CAKeyframeAnimation(keyPath: "transform.translation.x")
        drawShakeAnim.values = [0, -5, 0, 5, 0, -5, 0]
        drawShakeAnim.duration = 0.5
        drawShakeAnim.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        drawShowTitle.layer.add(drawShakeAnim, forKey: nil)
    }
}

enum DrawExitType {
    case menu
    case nextLevel
}

final class DrawShowBackground: UIImageView {
    init() {
        super.init(image: .drawShowDefBackground)
        contentMode = .scaleAspectFill
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class DrawShowImage: UIImageView {
    init(_ image: UIImage) {
        super.init(image: image)
        contentMode = .scaleAspectFit
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setSize(_ width: CGFloat) {
        guard let image else { return }
        let aspectRatio = image.size.height / image.size.width
        snp.makeConstraints { make in
            make.width.equalTo(width)
            make.height.equalTo(width * aspectRatio)
        }
    }
}

final class DrawShowButton: UIButton {
    private let drawShowImage: UIImage
    override var isHighlighted: Bool { didSet { setupHighlighted() }}

    init(_ image: UIImage) {
        self.drawShowImage = image
        super.init(frame: .zero)
        contentMode = .scaleAspectFill
        setDraw(image: image)
        addTarget(self, action: #selector(tapFeedbackTarget), for: .touchDown)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setDraw(image: UIImage) {
        setImage(image, for: .normal)
        setImage(image, for: .highlighted)
    }
    
    func settingsButtonSet(_ image: UIImage) {
        UIView.transition(with: self, duration: 0.15, options: .transitionCrossDissolve) { [weak self] in
            guard let self else { return }
            self.setDraw(image: image)
        }
    }
    
    func setSize(_ width: CGFloat) {
        let aspectRatio = drawShowImage.size.height / drawShowImage.size.width
        snp.makeConstraints { make in
            make.width.equalTo(width)
            make.height.equalTo(width * aspectRatio)
        }
    }
    
    @objc private func tapFeedbackTarget() {
        DrawShowSingleton.shared.drawShowButtonEffect()
    }
    
    private func setupHighlighted() {
        let scale: CGFloat = isHighlighted ? 0.95 : 1.0
        let options: UIView.AnimationOptions = [.beginFromCurrentState, .allowUserInteraction]
        
        UIView.animate(withDuration: 0.15, delay: 0, options: options) {
            self.transform = CGAffineTransform(scaleX: scale, y: scale)
        }
    }
}

final class DrawShowDefaults {
    static var isSoundEnabled: Bool {
        get { UserDefaults.standard.value(forKey: #function) as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: #function) }
    }
    
    static var isVibrationsEnabled: Bool {
        get { UserDefaults.standard.value(forKey: #function) as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: #function) }
    }
    
    static var firstAppStart: Bool {
        get { UserDefaults.standard.value(forKey: #function) as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: #function) }
    }
    
    static var drawBalance: Int {
        get { UserDefaults.standard.value(forKey: #function) as? Int ?? 0 }
        set { UserDefaults.standard.set(newValue, forKey: #function) }
    }
    
    static var drawSelectedModel: Int {
        get { UserDefaults.standard.value(forKey: #function) as? Int ?? 0 }
        set { UserDefaults.standard.set(newValue, forKey: #function) }
    }
    
    static var drawBuyedModels: [Int] {
        get { UserDefaults.standard.value(forKey: #function) as? [Int] ?? [0] }
        set { UserDefaults.standard.set(newValue, forKey: #function) }
    }
    
    static var drawOpenLevels: [Int] {
        get { UserDefaults.standard.value(forKey: #function) as? [Int] ?? [0] }
        set { UserDefaults.standard.set(newValue, forKey: #function) }
    }
    
    static var starsForLevels: [Int] {
        get { UserDefaults.standard.value(forKey: #function) as? [Int] ?? Array(repeating: 0, count: DrawShowLevelsEnum.allCases.count) }
        set { UserDefaults.standard.set(newValue, forKey: #function) }
    }
}

enum DrawShowLevelsEnum: Int, CaseIterable {
    case drawLevelOne
    case drawLevelTwo
    case drawLevelThree
    case drawLevelFour
    case drawLevelFive
    case drawLevelSix
    case drawLevelSeven
    case drawLevelEight
    case drawLevelNine
    case drawLevelTen
    case drawLevelEleven
    case drawLevelTwelve
    case drawLevelThirteen
    case drawLevelFourteen
    case drawLevelFifteen
    
    var isOpen: Bool {
        DrawShowDefaults.drawOpenLevels.contains(rawValue)
    }
    
    var startCount: Int {
        DrawShowDefaults.starsForLevels[rawValue]
    }
}

import AVFoundation

final class DrawShowSingleton {
    private let drawShowFeedbackGenerator: UIImpactFeedbackGenerator
    static let shared = DrawShowSingleton()
    
    private init() {
        self.drawShowFeedbackGenerator = UIImpactFeedbackGenerator()
    }
    
    private func drawShowSound() {
        if DrawShowDefaults.isSoundEnabled {
            AudioServicesPlaySystemSound(1104)
        }
    }
    
    internal func drawShowVibe() {
        if DrawShowDefaults.isVibrationsEnabled {
            drawShowFeedbackGenerator.impactOccurred()
        }
    }
    
    internal func drawShowButtonEffect() {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.drawShowSound()
            self.drawShowVibe()
        }
    }
}
