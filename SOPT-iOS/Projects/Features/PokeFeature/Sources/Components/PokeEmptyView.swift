//
//  PokeEmptyView.swift
//  PokeFeature
//
//  Created by sejin on 12/17/23.
//  Copyright © 2023 SOPT-iOS. All rights reserved.
//

import UIKit

import Core
import DSKit
import MDS
import Then

public final class PokeEmptyView: UIView {
    
    // MARK: - UI Components
    // TODO: - mds 이미지 적용 후 변경
    private let emptyImageView = UIImageView().then {
        $0.image = DSKitAsset.Assets.pokeEmptyGraphic.image
    }
    
    private let descriptionLabel = UILabel().then {
        $0.setTypography(Typography.label4, textColor: SemanticColor.Fg.Neutral.subtle, alignment: .center)
        $0.numberOfLines = 2
    }
    
    // MARK: - initialization
    
    init() {
        super.init(frame: .zero)
        self.setUI()
        self.setLayout()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - UI & Layout
    
    private func setUI() {
        self.backgroundColor = .clear
    }
    
    private func setLayout() {
        self.addSubviews(emptyImageView, descriptionLabel)
        
        emptyImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview()
            make.width.equalTo(64)
            make.height.equalTo(62)
        }
        
        descriptionLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(emptyImageView.snp.bottom).offset(14)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
    }
}

extension PokeEmptyView {
    @discardableResult
    public func setImage(with image: UIImage) -> Self {
        self.emptyImageView.image = image
        return self
    }
    
    @discardableResult
    public func setText(with text: String) -> Self {
        self.descriptionLabel.text = text
        self.descriptionLabel.setTypography(Typography.label4, textColor: SemanticColor.Fg.Neutral.subtle, alignment: .center)
        return self
    }
}
