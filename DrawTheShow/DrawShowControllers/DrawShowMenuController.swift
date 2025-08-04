import UIKit
import SnapKit

final class DrawShowMenuController: DrawShowParentController {
    private let drawLaunchEmblem = DrawShowImage(.drawShowLaunchEmblem)
    private let drawShowInfoButton = DrawShowButton(.drawShowInfoButton)
    private let drawShowSettingsButton = DrawShowButton(.drawShowSettingsButton)
    private let drawShowPlayButton = DrawShowButton(.drawShowPlayButton)
    private let drawShowShopButton = DrawShowButton(.drawShowShopButton)

    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupDrawShowMenu()
        
        self.drawShowInitAnimation()
    }
    
    private func setupDrawShowMenu() {
        addDrawShowBackground()
        addDrawShowTopButtons()
        addDrawShowMenuEmblem()
        addDrawShowBottomButtons()
    }
    
    private func addDrawShowTargets() {
        drawShowInfoButton.addTarget(self, action: #selector(drawShowInfoTarget), for: .touchUpInside)
        drawShowSettingsButton.addTarget(self, action: #selector(drawShowSettingsTarget), for: .touchUpInside)
        drawShowPlayButton.addTarget(self, action: #selector(drawShowPlayTarget), for: .touchUpInside)
        drawShowShopButton.addTarget(self, action: #selector(drawShowShopTarget), for: .touchUpInside)
    }
    
    @objc private func drawShowInfoTarget() {
        navigationController?.pushViewController(DrawShowInfoController(), animated: true)
    }
    
    @objc private func drawShowSettingsTarget() {
        let drawSettingsVc = DrawShowSettingsController()
        drawSettingsVc.modalPresentationStyle = .overFullScreen
        present(drawSettingsVc, animated: false)
    }
    
    @objc private func drawShowPlayTarget() {
        navigationController?.pushViewController(DrawShowLevelsController(), animated: true)
    }
    
    @objc private func drawShowShopTarget() {
        navigationController?.pushViewController(DrawShowShopController(), animated: true)
    }
    
    private func drawOnboardShowLogic() {
        if DrawShowDefaults.firstAppStart {
            DrawShowDefaults.firstAppStart.toggle()
            drawShowInfoTarget()
        }
    }
    
    private func drawShowInitAnimation() {
        UIView.animate(withDuration: 1, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.5, options: .curveEaseInOut) { [weak self] in
            guard let self else { return }
            self.drawShowInfoButton.transform = .identity
        }
        
        UIView.animate(withDuration: 1, delay: 0.15, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.5, options: .curveEaseInOut) { [weak self] in
            guard let self else { return }
            self.drawShowSettingsButton.transform = .identity
        } completion: { [weak self] isFinished in
            guard isFinished, let self else { return }
            self.addDrawShowTargets()
            self.drawOnboardShowLogic()
        }
        
        UIView.animate(withDuration: 2.5, delay: 0.4, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.5, options: .curveEaseInOut) { [weak self] in
            guard let self else { return }
            self.drawLaunchEmblem.transform = .identity
            self.drawShowPlayButton.transform = .identity
        }
        
        UIView.animate(withDuration: 2.5, delay: 0.55, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.5, options: .curveEaseInOut) { [weak self] in
            guard let self else { return }
            self.drawShowShopButton.transform = .identity
        }
    }
}

extension DrawShowMenuController {
    private func addDrawShowTopButtons() {
        view.addSubview(drawShowInfoButton)
        view.addSubview(drawShowSettingsButton)
        
        drawShowInfoButton.setSize(DrawShowScreen.width * 0.18)
        drawShowSettingsButton.setSize(DrawShowScreen.width * 0.18)
        
        drawShowInfoButton.transform = CGAffineTransform(translationX: 0, y: -DrawShowScreen.width * 0.35)
        drawShowSettingsButton.transform = CGAffineTransform(translationX: 0, y: -DrawShowScreen.width * 0.35)
        
        drawShowInfoButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(16)
            make.leading.equalToSuperview().offset(16)
        }
        
        drawShowSettingsButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(16)
            make.trailing.equalToSuperview().offset(-16)
        }
    }
    
    private func addDrawShowMenuEmblem() {
        view.addSubview(drawLaunchEmblem)
        
        drawLaunchEmblem.setSize(DrawShowScreen.width * 0.8)
        
        drawLaunchEmblem.transform = CGAffineTransform(translationX: 0, y: -DrawShowScreen.width * 1.3)
        
        drawLaunchEmblem.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(drawShowSettingsButton.snp.bottom).offset(DrawShowScreen.width * 0.1)
        }
    }
    
    private func addDrawShowBottomButtons() {
        view.addSubview(drawShowPlayButton)
        view.addSubview(drawShowShopButton)
        
        drawShowPlayButton.setSize(DrawShowScreen.width * 0.55)
        drawShowShopButton.setSize(DrawShowScreen.width * 0.55)
        
        drawShowPlayButton.transform = CGAffineTransform(translationX: 0, y: DrawShowScreen.width * 0.65)
        drawShowShopButton.transform = CGAffineTransform(translationX: 0, y: DrawShowScreen.width * 0.65)
        
        drawShowShopButton.snp.makeConstraints { make in
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-DrawShowScreen.width * 0.13)
            make.centerX.equalToSuperview()
        }
        
        drawShowPlayButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalTo(drawShowShopButton.snp.top).offset(-6)
        }
    }
}

