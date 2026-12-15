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
        
        // 탭바가 이미 있으면 위에서 탭을 선택했으므로 다시 만들지 않는다.
        // (비동기 응답이 뒤늦게 selectedIndex를 덮어써 사용자가 누른 탭이 바뀌는 경쟁 상태 방지)
        if self.isDestination == true, coordinator.tabBarController == nil {
            Task { [weak coordinator] in
                await coordinator?.runTabBarFlow(initSelectedTabType: .soptamp)
            }
        }
        return coordinator.runStampFlow()
    }
}
