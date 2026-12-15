//
//  MissionView.swift
//  Presentation
//
//  Created by 양수빈 on 2022/12/04.
//  Copyright © 2022 SOPT-Stamp-iOS. All rights reserved.
//

import UIKit

import Combine
import SnapKit

import Core
import MDS
import Then

final class MissionView: UIView {
    
    // MARK: - UI Component
    
    private lazy var defaultStarView = STStarView(starScale: 14, spacing: 10, level: .levelOne)
    private lazy var levelTenStarView = STLevelTenStarView()
    
    private let missionLabel = UILabel().then {
        $0.textAlignment = .center
        $0.numberOfLines = 2
    }
    
    // MARK: - Properties
    
    // MARK: - Initialize
    
    private override init(frame: CGRect) {
        super.init(frame: frame)
        
        self.setUI()
    }
    
    public convenience init(level: StarViewLevel, mission: String) {
        self.init()
        self.setMissionLabelText(mission)
        self.setLayout(level: level)
        defaultStarView.setStarColor(level: level)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - UI & Layout
    
    private func setUI() {
        self.backgroundColor = SemanticColor.Bg.Layer.default
        self.layer.cornerRadius = BaseRadius.Base.r10
    }
    
    private func setLayout(level: StarViewLevel) {
        defaultStarView.removeFromSuperview()
        levelTenStarView.removeFromSuperview()
        
        let starView = level == .levelTen ? levelTenStarView : defaultStarView
        
        self.addSubviews([starView, missionLabel])
        
        starView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().inset(10)
        }
        
        missionLabel.snp.makeConstraints { make in
            make.top.equalTo(starView.snp.bottom).offset(6)
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview().inset(8)
        }
    }
}

// MARK: - Methods

extension MissionView {
    public func setStarLevel(_ starLevel: Int) {
        guard let level = StarViewLevel(rawValue: starLevel) else { return }
        
        setLayout(level: level)
        if level != .levelTen {
            defaultStarView.setStarColor(level: level)
        }
    }
    public func setMissionLabelText(_ mission: String) {
        if !mission.contains("\n") && mission.count >= 24 {
            self.missionLabel.text = mission.setLineBreakAtMiddle()
        } else {
            self.missionLabel.text = mission
        }

        self.missionLabel.setTypography(Typography.body2,
                                        textColor: SemanticColor.Fg.Neutral.bold)
    }
}

