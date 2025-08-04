import UIKit
import SnapKit

final class DrawShowInfoController: DrawShowParentController {
    private let drowShowPlayButton = DrawShowButton(.drawShowPlayButton)
    private let drowInfoCard = DrawShowImage(.drawShowOnboardCard)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupDrawInfoController()
    }
    
    private func setupDrawInfoController() {
        addDrawShowBackground()
        addDrawShowBackButton()
        addDrawTitle(.drawShowInfoTitle)
        setupDrawElements()
    }
    
    private func setupDrawElements() {
        view.addSubview(drowShowPlayButton)
        view.addSubview(drowInfoCard)
        
        drowShowPlayButton.setSize(DrawShowScreen.width * 0.55)
        drowInfoCard.setSize(DrawShowScreen.width * 0.76)
        drowShowPlayButton.addTarget(self, action: #selector(drawBackTarget), for: .touchUpInside)
        
        drowShowPlayButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-16)
        }
        
        drowInfoCard.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview()
        }
    }
}

