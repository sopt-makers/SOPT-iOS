//
//  StampBuilder.swift
//  StampFeature
//
//  Created by Jae Hyun Lee on 6/2/25.
//  Copyright © 2025 SOPT-iOS. All rights reserved.
//

import UIKit

import Core
import Domain
import BaseFeatureDependency
@_exported import StampFeatureInterface

public
final class StampBuilder {
    @Injected public var missionListRepository: MissionListRepositoryInterface
    @Injected public var rankingRepository: RankingRepositoryInterface
    @Injected public var listDetailRepository: ListDetailRepositoryInterface
    @Injected public var appjamRankingRepository: AppjamRankingRepositoryInterface

    public init() { }
}

extension StampBuilder: StampFeatureBuildable {
    public func makeMissionListVC(
        sceneType: MissionListSceneType,
        isRouteFromTabBar: Bool,
        isAppjamOverride: Bool?,
        coordinator: Coordinator
    ) -> MissionListPresentable {
        let useCase = DefaultMissionListUseCase(repository: missionListRepository)
        let viewModel = MissionListViewModel(
            useCase: useCase,
            sceneType: sceneType,
            isAppjamOverride: isAppjamOverride,
            coordinator: coordinator
        )
        let missionListVC = MissionListVC(viewModel: viewModel, isRouteFromTabBar: isRouteFromTabBar)
   
        return (missionListVC, viewModel)
    }

    public func makeListDetailVC(
        sceneType: ListDetailSceneType,
        starLevel: StarViewLevel,
        missionId: Int,
        missionTitle: String,
        otherUserName: String?,
        isAppjam: Bool
    ) -> ListDetailPresentable {
        let useCase = DefaultListDetailUseCase(repository: listDetailRepository)
        let viewModel = ListDetailViewModel(
            useCase: useCase,
            sceneType: sceneType,
            isAppjam: isAppjam,
            starLevel: starLevel,
            missionId: missionId,
            missionTitle: missionTitle,
            otherUsername: otherUserName
        )
        let listDetailVC = ListDetailVC(viewModel: viewModel)
        return (listDetailVC, viewModel)
    }

    public func makeMissionCompletedVC(
        starLevel: StarViewLevel,
        completionHandler: (() -> Void)?
    ) -> UIViewController {
        let missionCompletedVC = MissionCompletedVC()
            .setLevel(starLevel)
        missionCompletedVC.completionHandler = completionHandler
        missionCompletedVC.modalPresentationStyle = .overFullScreen
        missionCompletedVC.modalTransitionStyle = .crossDissolve
        return missionCompletedVC
    }

    public func makeRankingVC(rankingViewType: RankingViewType) -> RankingPresentable {
        let useCase = DefaultRankingUseCase(repository: rankingRepository)
        let viewModel = RankingViewModel(
            rankingViewType: rankingViewType,
            useCase: useCase
        )
        let rankingVC = RankingVC(
            rankingViewType: rankingViewType,
            viewModel: viewModel
        )
        return (rankingVC, viewModel)
    }

    public func makePartRankingVC(rankingViewType: RankingViewType) -> PartRankingPresentable {
        let useCase = DefaultRankingUseCase(repository: rankingRepository)
        let viewModel = PartRankingViewModel(rankingViewType: rankingViewType, useCase: useCase)
        let partRankingVC = PartRankingVC(
            rankingViewType: rankingViewType,
            viewModel: viewModel
        )
        return (partRankingVC, viewModel)
    }

    public func makeClapListVC(stampId: Int, nickname: String) -> ClapListPresentable {
        let useCase = DefaultListDetailUseCase(repository: listDetailRepository)
        let viewModel = ClapListViewModel(useCase: useCase)
        viewModel.stampId = stampId
        viewModel.nickname = nickname
        let clapListVC = ClapListVC(viewModel: viewModel)
        return (clapListVC, viewModel)
    }
    
    public func makeAppJamRankingVC() -> AppJamRankingPresentable {
        let useCase = DefaultAppjamRankingUseCase(repository: appjamRankingRepository)
        let viewModel = AppJamRankingViewModel(useCase: useCase)
        let appJamRankingVC = AppJamRankingVC(viewModel: viewModel)
        return (appJamRankingVC, viewModel)
    }
}
