import UIKit
import SnapKit

final class DrawShowLaunchController: DrawShowParentController {
    private let drawLaunchEmblem = DrawShowImage(.drawShowLaunchEmblem)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupDrawShowController()
    }
    
    private func setupDrawShowController() {
        addDrawShowBackground()
        addDrawShowLaunchEmblem()
        startDrawLaunch()
    }
    
    private func startDrawLaunch() {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            Timer.scheduledTimer(withTimeInterval: 3, repeats: false) { _ in
                self.prepareDrawView {
                    self.setDrawMenuRoot()
                }
            }
        }
    }
    
    private func setDrawMenuRoot() {
        let drawMenuVc = UINavigationController(rootViewController: DrawShowMenuController())
        (UIApplication.shared.delegate as? AppDelegate)?.window?.rootViewController = drawMenuVc
    }
    
    private func addDrawShowLaunchEmblem() {
        view.addSubview(drawLaunchEmblem)
        
        drawLaunchEmblem.setSize(DrawShowScreen.width * 0.6)
        
        drawLaunchEmblem.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        let drawScaleAnimation = CAKeyframeAnimation(keyPath: "transform.scale")
        drawScaleAnimation.values = [1.0, 0.9, 0.95, 1.1, 1.0]
        drawScaleAnimation.duration = 1
        drawScaleAnimation.repeatCount = .infinity
        drawScaleAnimation.autoreverses = true
        drawScaleAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        
        drawLaunchEmblem.layer.add(drawScaleAnimation, forKey: nil)
    }
    
    private func prepareDrawView(completion: @escaping () -> ()) {
        drawLaunchEmblem.snp.remakeConstraints { make in
            drawLaunchEmblem.setSize(DrawShowScreen.width * 1.4)
            make.center.equalToSuperview()
        }
        
        UIView.animate(withDuration: 0.5) { [weak self] in
            guard let self else { return }
            self.drawLaunchEmblem.alpha = 0
            self.view.layoutIfNeeded()
        } completion: { isFinish in
            if isFinish {
                completion()
            }
        }
    }
}

struct DrawShowScreen {
    static let width = UIScreen.main.bounds.width
    static let size = UIScreen.main.bounds.size
}

