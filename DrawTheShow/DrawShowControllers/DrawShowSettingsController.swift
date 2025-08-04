import UIKit
import SnapKit
import StoreKit

final class DrawShowSettingsController: DrawShowParentController {
    private let drawShowSettingsFrame = DrawShowImage(.settingsDrawFrame)
    private let drawShowVibroButton = DrawShowButton(.drawVibroOn)
    private let drawShowSoundButton = DrawShowButton(.drawSoundOn)
    private let drawShowRateButton = DrawShowButton(.drawRateUs)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupDrawShowController()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        drawShowVc()
    }
    
    private func setupDrawShowController() {
        setupAppearableState()
        setupDrawSettingsButtons()
        setupSettingsElements()
    }
    
    private func setupSettingsElements() {
        view.addSubview(drawShowSettingsFrame)
        view.addSubview(drawShowVibroButton)
        view.addSubview(drawShowSoundButton)
        view.addSubview(drawShowRateButton)
        
        view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(drawTapTarget)))
        
        drawShowSettingsFrame.setSize(DrawShowScreen.width * 0.8)
        drawShowVibroButton.setSize(DrawShowScreen.width * 0.17)
        drawShowSoundButton.setSize(DrawShowScreen.width * 0.17)
        drawShowRateButton.setSize(DrawShowScreen.width * 0.17)
        
        drawShowSoundButton.addTarget(self, action: #selector(drawSoundTarget), for: .touchUpInside)
        drawShowVibroButton.addTarget(self, action: #selector(drawVibroTarget), for: .touchUpInside)
        drawShowRateButton.addTarget(self, action: #selector(drawRateTraget), for: .touchUpInside)
        
        drawShowSettingsFrame.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        drawShowVibroButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(DrawShowScreen.width * 0.065)
        }
        
        drawShowSoundButton.snp.makeConstraints { make in
            make.centerY.equalTo(drawShowVibroButton)
            make.trailing.equalTo(drawShowVibroButton.snp.leading).offset(-DrawShowScreen.width * 0.04)
        }
        
        drawShowRateButton.snp.makeConstraints { make in
            make.centerY.equalTo(drawShowVibroButton)
            make.leading.equalTo(drawShowVibroButton.snp.trailing).offset(DrawShowScreen.width * 0.04)
        }
    }
    
    private func setupDrawSettingsButtons() {
        let soundImage: UIImage = DrawShowDefaults.isSoundEnabled ? .drawSoundOn : .drawSoundOff
        let vibroImage: UIImage = DrawShowDefaults.isVibrationsEnabled ? .drawVibroOn : .drawVibroOff
        
        drawShowSoundButton.settingsButtonSet(soundImage)
        drawShowVibroButton.settingsButtonSet(vibroImage)
    }
    
    @objc private func drawSoundTarget() {
        DrawShowDefaults.isSoundEnabled.toggle()
        setupDrawSettingsButtons()
    }
    
    @objc private func drawVibroTarget() {
        DrawShowDefaults.isVibrationsEnabled.toggle()
        setupDrawSettingsButtons()
    }
    
    @objc private func drawRateTraget() {
        guard let scene = view.window?.windowScene else { return }
        SKStoreReviewController.requestReview(in: scene)
    }
    
    @objc private func drawTapTarget() {
        closeDrawAppearableView(with: .menu)
    }
}

