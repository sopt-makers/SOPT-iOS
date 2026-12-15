//
//  StampCoordinator.swift
//  StampFeature
//
//  Created by Jae Hyun Lee on 6/3/25.
//  Copyright © 2025 SOPT-iOS. All rights reserved.
//

import UIKit
import Combine

import Core
import Domain
import BaseFeatureDependency
import StampFeatureInterface
import SafariServices
import AppMyPageFeatureInterface

public final class StampCoordinator: BaseCoordinator {

    // MARK: - Properties

    private let factory: StampFeatureBuildable
    private let mypageFactory: MyPageFeatureBuildable
    private let navigationController: UINavigationController
    private weak var rootController: UINavigationController?

    // MARK: - Init

    public init(
        navigationController: UINavigationController,
        factory: StampFeatureBuildable,
        mypageFactory: MyPageFeatureBuildable
    ) {
        self.navigationController = navigationController
        self.factory = factory
        self.mypageFactory = mypageFactory
    }

    // MARK: - Coordinator Life Cycle

    /// - Parameter appjamOverride: 딥링크로 앱잼/솝탬프 화면을 직접 지정할 때 사용합니다. nil이면 서버의 `isAppjamMode` 값을 따릅니다.
    public func start(isRouteFromTabBar: Bool = true, appjamOverride: Bool? = nil) {
        showMissionList(sceneType: .default, isRouteFromTabBar: isRouteFromTabBar, appjamOverride: appjamOverride)
    }

    public override func start() {
        start(isRouteFromTabBar: true)
    }

    // MARK: - Navigation

    private func showMissionList(sceneType: MissionListSceneType, isRouteFromTabBar: Bool, appjamOverride: Bool?) {
        var missionList = factory.makeMissionListVC(
            sceneType: sceneType,
            isRouteFromTabBar: isRouteFromTabBar,
            isAppjamOverride: appjamOverride,
            coordinator: self
        )

        if isRouteFromTabBar {
            self.rootController = self.navigationController
            self.navigationController.setViewControllers([missionList.vc], animated: false)
        } else {
            let navController = UINavigationController(rootViewController: missionList.vc)
            navController.modalPresentationStyle = .overFullScreen
            self.rootController = navController

            missionList.vm.onNaviBackTap = { [weak self] in
                guard let self else { return }
                self.navigationController.dismiss(animated: true)
            }

            self.navigationController.present(navController, animated: true)
        }

        missionList.vm.onEditTap = { [weak self] in
            guard let self else { return }
            let vc = self.mypageFactory.makeSentenceEditVC()
            self.rootController?.pushViewController(vc, animated: true)
        }
        missionList.vm.onPartRankingButtonTap = { [weak self] rankingViewType in
            guard let self else { return }
            self.runRankingFlow(rankingViewType: rankingViewType)
        }

        missionList.vm.onCurrentGenerationRankingButtonTap = { [weak self] rankingViewType in
            guard let self else { return }
            self.runRankingFlow(rankingViewType: rankingViewType)
        }

        missionList.vm.onCellTap = { [weak self] model, username in
            guard let self else { return }
            
            // 목록이 앱잼 모드인지에 따라 상세도 앱잼/일반 API를 구분해서 사용한다.
            let isAppjam = appjamOverride ?? UserDefaultKeyList.User.getAppjamMode()
            self.showMissionDetail(model, username, isAppjam: isAppjam)
        }

        missionList.vm.onReportButtonTap = { [weak self] in
            guard let self else { return }
            guard let url = UserDefaultKeyList.Soptamp.reportUrl else { return }
            let safariViewController = SFSafariViewController(url: URL(string: url)!)
            safariViewController.playgroundStyle()
            self.rootController?.present(safariViewController, animated: true)
        }

        missionList.vm.onAppJamRankingButtonTap = { [weak self] in
            guard let self else { return }
            self.runRankingFlow(rankingViewType: .appJamRanking)
        }
    }
}

// MARK: - MissionDetailFlow

extension StampCoordinator {
    public func runOtherMissionList(username: String, sentence: String) {
        showOtherMissionList(username, sentence)
    }

    public func runMissionDetailById(missionId: Int, level: Int, missionTitle: String, username: String?) {
        let model = MissionListModel(
            id: missionId,
            title: missionTitle,
            level: level,
            isCompleted: true
        )
        showMissionDetail(model, username, isAppjam: false)
    }

    @available(*, deprecated, message: "⚠️ 앱잼 템프인지 일반 미션인지 확인했나요? isAppjam 파라미터로 분기해주세요!")
    //TODO: - isAppjam 기본값 제거
    private func showMissionDetail(_ model: MissionListModel, _ username: String?, isAppjam: Bool = false) {
        guard let starLevel = StarViewLevel.init(rawValue: model.level) else { return }
        
        var missionDetail = factory.makeListDetailVC(
            sceneType: model.toListDetailSceneType(),
            starLevel: starLevel,
            missionId: model.id,
            missionTitle: model.title,
            otherUserName: isAppjam ? model.ownerName : username,
            isAppjam: isAppjam
        )

        missionDetail.vm.onComplete = { [weak self] starViewLevel, handler in
            guard let self else { return }
            self.showMissionComplete(starViewLevel) { [weak self] in
                handler?()
                self?.rootController?.popToRootViewController(animated: true)
            }
        }

        missionDetail.vm.onNaviBackTap = { [weak self] in
            guard let self else { return }
            self.rootController?.popViewController(animated: true)
        }

        missionDetail.vm.onViewClapListTap = { [weak self] stampId, nickname in
            guard let self else { return }
            self.showClapList(stampId: stampId, nickname: nickname)
        }

        missionDetail.vc.hidesBottomBarWhenPushed = true
        rootController?.pushViewController(missionDetail.vc, animated: true)
    }

    private func showMissionComplete(_ level: StarViewLevel, _ handler: (() -> Void)?) {
        let missionCompleted = factory.makeMissionCompletedVC(
            starLevel: level,
            completionHandler: handler
        )

        rootController?.present(missionCompleted, animated: true)
    }
}

// MARK: - RankingFlow

extension StampCoordinator {
    public func runRankingFlow(rankingViewType: RankingViewType) {
        switch rankingViewType {
        case .currentGeneration, .individualRankingInPart:
            showRanking(rankingViewType: rankingViewType)
        case .partRanking:
            showPartRanking(rankingViewType)
        case .appJamRanking:
            showAppJamRanking()
        }
    }

    private func showRanking(rankingViewType: RankingViewType) {
        var ranking = factory.makeRankingVC(rankingViewType: rankingViewType)

        ranking.vm.onCellTap = { [weak self] (username, sentence) in
            guard let self else { return }
            self.showOtherMissionList(username, sentence)
        }

        ranking.vm.onNaviBackTap = { [weak self] in
            guard let self else { return }
            self.rootController?.popViewController(animated: true)
        }

        ranking.vc.hidesBottomBarWhenPushed = true
        rootController?.pushViewController(ranking.vc, animated: true)
    }

    private func showPartRanking(_ rankingViewType: RankingViewType) {
        var ranking = factory.makePartRankingVC(rankingViewType: rankingViewType)

        ranking.vm.onCellTap = { [weak self] part in
            guard let self else { return }
            self.showRanking(rankingViewType: .individualRankingInPart(part: part))
        }

        ranking.vm.onNaviBackTap = { [weak self] in
            guard let self else { return }
            self.rootController?.popViewController(animated: true)
        }

        ranking.vm.onRightButtonTap = { [weak self] in
            guard let self else { return }
            let vc = self.mypageFactory.makeSentenceEditVC()
            self.rootController?.pushViewController(vc, animated: true)
        }
        
        ranking.vc.hidesBottomBarWhenPushed = true
        rootController?.pushViewController(ranking.vc, animated: true)
    }
    
    private func showAppJamRanking() {
        var ranking = factory.makeAppJamRankingVC()
        
        ranking.vm.onNaviBackTap = { [weak self] in
            guard let self else { return }
            self.rootController?.popViewController(animated: true)
        }
        
        ranking.vm.onNetworkError = { [weak self] in
            guard let self else { return }
            AlertUtils.presentNetworkAlertVC()
        }
        
        ranking.vm.onTeamTap = { [weak self] teamName, teamNumber in
            guard let self else { return }
            self.showAppJamTeamMissionList(teamName: teamName, teamNumber: teamNumber)
        }
        
        ranking.vm.onMissionTap = { [weak self] missionId, nickname in
            guard let self else { return }
            self.showMissionDetailById(missionId, nickname)
        }
        
        rootController?.pushViewController(ranking.vc, animated: true)
    }
    
    private func showAppJamTeamMissionList(teamName: String, teamNumber: String) {
        var teamMissionList = factory.makeMissionListVC(
            sceneType: .appJamTeam(teamName: teamName, teamNumber: teamNumber),
            isRouteFromTabBar: false,
            isAppjamOverride: nil,
            coordinator: self
        )
        
        teamMissionList.vm.onNaviBackTap = { [weak self] in
            guard let self else { return }
            self.rootController?.popViewController(animated: true)
        }
        
        teamMissionList.vm.onSwiped = { [weak self] in
            guard let self else { return }
            self.rootController?.popViewController(animated: true)
        }
        
        teamMissionList.vm.onCellTap = { [weak self] model, username in
            guard let self else { return }
            self.showMissionDetail(model, username, isAppjam: true)
        }
        
        rootController?.pushViewController(teamMissionList.vc, animated: true)
    }

    private func showOtherMissionList(_ username: String, _ sentence: String) {
        var otherMissionList = factory.makeMissionListVC(
            sceneType: .ranking(userName: username, sentence: sentence),
            isRouteFromTabBar: false,
            isAppjamOverride: nil,
            coordinator: self
        )

        otherMissionList.vm.onNaviBackTap = { [weak self] in
            guard let self else { return }
            self.rootController?.popViewController(animated: true)
        }

        otherMissionList.vm.onSwiped = { [weak self] in
            guard let self else { return }
            self.rootController?.popViewController(animated: true)
        }

        otherMissionList.vm.onCellTap = { [weak self] model, username in
            guard let self else { return }
            self.showMissionDetail(model, username, isAppjam: false)
        }

        rootController?.pushViewController(otherMissionList.vc, animated: true)
    }
    
    private func showMissionDetailById(_ missionId: Int, _ nickname: String) {
        guard let starLevel = StarViewLevel.init(rawValue: 2) else { return }

        var missionDetail = factory.makeListDetailVC(
            sceneType: .completed,
            starLevel: starLevel,
            missionId: missionId,
            missionTitle: "",
            otherUserName: nickname,
            isAppjam: true
        )

        missionDetail.vm.onComplete = { [weak self] starViewLevel, handler in
            guard let self else { return }
            self.showMissionComplete(starViewLevel) { [weak self] in
                handler?()
                self?.rootController?.popToRootViewController(animated: true)
            }
        }

        missionDetail.vm.onNaviBackTap = { [weak self] in
            guard let self else { return }
            self.rootController?.popViewController(animated: true)
        }

        missionDetail.vm.onViewClapListTap = { [weak self] stampId, nickname in
            guard let self else { return }
            self.showClapList(stampId: stampId, nickname: nickname)
        }
        
        missionDetail.vc.hidesBottomBarWhenPushed = true
        rootController?.pushViewController(missionDetail.vc, animated: true)
    }
}

// MARK: - ClapListFlow

extension StampCoordinator {
    public func showClapList(stampId: Int, nickname: String) {
        var clapList = factory.makeClapListVC(
            stampId: stampId,
            nickname: nickname
        )

        clapList.vm.onNaviBackTap = { [weak self] in
            guard let self else { return }
            self.rootController?.dismiss(animated: true)
        }

        clapList.vm.onCellTap = { [weak self] username, sentence in
            guard let self else { return }
            guard let username else { return }

            self.rootController?.dismiss(animated: true) {
                self.showOtherMissionList(username, sentence ?? "")
            }
        }

        clapList.vc.modalPresentationStyle = .overFullScreen
        clapList.vc.modalTransitionStyle = .crossDissolve
        self.rootController?.topViewController?.present(clapList.vc, animated: true)
    }
}
