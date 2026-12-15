//
//  StampFeatureBuildable.swift
//  StampFeatureInterface
//
//  Created by Jae Hyun Lee on 6/2/25.
//  Copyright © 2025 SOPT-iOS. All rights reserved.
//

import UIKit

import Core
import Domain
import BaseFeatureDependency

public protocol StampFeatureBuildable {
    /// - Parameter isAppjamOverride: 딥링크 등으로 앱잼/솝탬프 화면을 직접 지정할 때 사용합니다. nil이면 서버의 `isAppjamMode` 값을 따릅니다.
    func makeMissionListVC(
        sceneType: MissionListSceneType,
        isRouteFromTabBar: Bool,
        isAppjamOverride: Bool?,
        coordinator: Coordinator
    ) -> MissionListPresentable
    func makeListDetailVC(
        sceneType: ListDetailSceneType,
        starLevel: StarViewLevel,
        missionId: Int,
        missionTitle: String,
        otherUserName: String?,
        isAppjam: Bool
    ) -> ListDetailPresentable
    func makeMissionCompletedVC(
        starLevel: StarViewLevel,
        completionHandler: (() -> Void)?
    ) -> UIViewController
    func makeRankingVC(rankingViewType: RankingViewType) -> RankingPresentable
    func makePartRankingVC(rankingViewType: RankingViewType) -> PartRankingPresentable
    func makeClapListVC(stampId: Int, nickname: String) -> ClapListPresentable
    func makeAppJamRankingVC() -> AppJamRankingPresentable
}
