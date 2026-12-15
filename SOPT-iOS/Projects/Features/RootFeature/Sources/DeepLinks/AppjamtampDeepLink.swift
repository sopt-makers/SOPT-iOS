//
//  AppjamtampDeepLink.swift
//  RootFeature
//
//  Created by Cursor on 2026/01/11.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import Foundation
import BaseFeatureDependency
import StampFeature
import Core

public struct AppjamtampDeepLink: DeepLinkExecutable {
    public let name = "appjamtamp"
    public let children: [DeepLinkExecutable] = []
    public var isDestination: Bool = false

    public func execute(with coordinator: Coordinator, queryItems: [URLQueryItem]?) -> Coordinator? {
        guard let coordinator = coordinator as? ApplicationCoordinator else { return nil }

        if let index = TabBarItemType.soptamp.getTabIndex(in: coordinator.activeTabTypes) {
            coordinator.tabBarController?.selectedIndex = index
        }

        // /appjamtamp는 서버의 isAppjamMode와 무관하게 앱잼 화면으로 이동한다.
        if self.isDestination == true {
            Task { [weak coordinator] in
                await coordinator?.runTabBarFlow(initSelectedTabType: .soptamp, stampAppjamOverride: true)
            }
        }
        return coordinator.runStampFlow(appjamOverride: true)
    }
}

