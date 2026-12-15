//
//  SoptampDeepLink.swift
//  RootFeature
//
//  Created by sejin on 2023/10/28.
//  Copyright © 2023 SOPT-iOS. All rights reserved.
//

import Foundation
import BaseFeatureDependency
import StampFeature
import Core

public struct SoptampDeepLink: DeepLinkExecutable {
    public let name = "soptamp"
    public let children: [DeepLinkExecutable] = [SoptampCurrentGenerationRankingDeepLink(), SoptampEntirePartRankingDeepLink()]
    public var isDestination: Bool = false

    public func execute(with coordinator: Coordinator, queryItems: [URLQueryItem]?) -> Coordinator? {
        guard let coordinator = coordinator as? ApplicationCoordinator else { return nil }
  
        if let index = TabBarItemType.soptamp.getTabIndex(in: coordinator.activeTabTypes) {
            coordinator.tabBarController?.selectedIndex = index
        }
        
        // /soptamp가 목적지면 서버의 isAppjamMode와 무관하게 솝탬프 화면으로 이동한다.
        // 하위 딥링크(랭킹 등)가 이어질 때는 기존처럼 서버 값을 따른다.
        let appjamOverride: Bool? = self.isDestination ? false : nil

        if self.isDestination == true {
            Task { [weak coordinator] in
                await coordinator?.runTabBarFlow(initSelectedTabType: .soptamp, stampAppjamOverride: appjamOverride)
            }
        }
        return coordinator.runStampFlow(appjamOverride: appjamOverride)
    }
}
