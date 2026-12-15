//
//  MissionListViewModel.swift
//  PresentationTests
//
//  Created by Junho Lee on 2022/12/03.
//  Copyright © 2022 SOPT-Stamp-iOS. All rights reserved.
//

import Combine
import Foundation

import Core
import Domain
import BaseFeatureDependency

public class MissionListViewModel: MissionListViewModelType {
    
    // MARK: - Trigger
    
    public var onSwiped: (() -> Void)?
    public var onNaviBackTap: (() -> Void)?
    public var onPartRankingButtonTap: ((StampFeatureInterface.RankingViewType) -> Void)?
    public var onCurrentGenerationRankingButtonTap: ((StampFeatureInterface.RankingViewType) -> Void)?
    public var onEditTap: (() -> Void)?
    public var onCellTap: ((Domain.MissionListModel, String?) -> Void)?
    public var onReportButtonTap: (() -> Void)?
    public var onAppJamRankingButtonTap: (() -> Void)?
    
    // MARK: - Properties
    
    private let useCase: MissionListUseCase
    private let coordinator: AnyCoordinatorObject
    private var cancelBag = CancelBag()
    public var missionListsceneType: MissionListSceneType!
    private var isAppjamMode: Bool?
    /// 딥링크로 앱잼/솝탬프 화면이 지정된 경우의 값. nil이면 서버의 `isAppjamMode`를 따른다.
    private let isAppjamOverride: Bool?
    private var missionTypeSelected: CurrentValueSubject<MissionListFetchType, Never>!
    
    // MARK: - Inputs
    
    public struct Input {
        let viewDidLoad: Driver<Void>
        let viewWillAppear: Driver<Void>
        let missionTypeSelected: CurrentValueSubject<MissionListFetchType, Never>
        let swipeHandler: Driver<Void>
        let naviBackButtonTapped: Driver<Void>
        let partRankingButtonTapped: PassthroughSubject<StampFeatureInterface.RankingViewType, Never>
        let currentGenerationRankingButtonTapped: PassthroughSubject<StampFeatureInterface.RankingViewType, Never>
        let editButtonTapped: Driver<Void>
        let reportButtonTapped: Driver<Void>
        let appjamRankingButtonTapped: Driver<Void>
    }
    
    // MARK: - Outputs
    
    public class Output: NSObject {
        @Published var missionListModel: [MissionListModel]?
        @Published var usersActivateGenerationStatus: UsersActiveGenerationStatusViewResponse?
        @Published var reportUrl: SoptampReportUrlModel?
        @Published var appjamInfo: AppjamMissionListModel?
        @Published var isAppjamMode: Bool?
        var needNetworkAlert = PassthroughSubject<Void, Never>()
        @Published var isLoading: Bool = false
    }
    
    // MARK: - init
    
    public init(useCase: MissionListUseCase,
                sceneType: MissionListSceneType,
                isAppjamOverride: Bool? = nil,
                coordinator: Coordinator
    ) {
        self.useCase = useCase
        self.missionListsceneType = sceneType
        self.isAppjamOverride = isAppjamOverride
        self.coordinator = coordinator
    }
}

extension MissionListViewModel {
    public func transform(from input: Input, cancelBag: CancelBag) -> Output {
        self.missionTypeSelected = input.missionTypeSelected

        let output = Output()
        self.bindOutput(output: output, cancelBag: cancelBag)
        
        input.viewDidLoad
            .withUnretained(self)
            .sink { owner, _ in
                owner.useCase.updateCurrentSoptampUserInfo()
                if case .default = owner.missionListsceneType {
                    output.isLoading = true
                    let isAppjamMode = owner.isAppjamOverride ?? owner.useCase.fetchIsAppjamMode()
                    owner.isAppjamMode = isAppjamMode
                    output.isAppjamMode = isAppjamMode
                }
            }.store(in: cancelBag)
        
        input.viewWillAppear
            .withUnretained(self)
            .sink { owner, _ in
                owner.fetchMissionList(type: input.missionTypeSelected.value)
                owner.useCase.fetchIsActiveGenerationUser()
            }.store(in: cancelBag)
        
        input.missionTypeSelected
            .dropFirst()
            .withUnretained(self)
            .sink { owner, fetchType in
                owner.fetchMissionListByType(type: fetchType)
            }.store(in: cancelBag)
        
        input.swipeHandler
            .first()
            .withUnretained(self)
            .sink { owner, _ in
                owner.onSwiped?()
            }.store(in: cancelBag)
        
        input.naviBackButtonTapped
            .withUnretained(self)
            .sink { owner, _ in
                owner.onNaviBackTap?()
            }.store(in: cancelBag)
        
        input.partRankingButtonTapped
            .withUnretained(self)
            .sink { owner, rankingViewType in
                owner.onPartRankingButtonTap?(rankingViewType)
            }.store(in: cancelBag)
        
        input.currentGenerationRankingButtonTapped
            .withUnretained(self)
            .sink { owner, rankingViewType in
                owner.onCurrentGenerationRankingButtonTap?(rankingViewType)
            }.store(in: cancelBag)
        
        input.editButtonTapped
            .withUnretained(self)
            .sink { owner, _ in
                owner.onEditTap?()
            }.store(in: cancelBag)
        
        input.reportButtonTapped
            .withUnretained(self)
            .sink { owner, _ in
                owner.onReportButtonTap?()
            }.store(in: cancelBag)
        
        input.appjamRankingButtonTapped
            .withUnretained(self)
            .sink { owner, _ in
                owner.onAppJamRankingButtonTap?()
            }.store(in: cancelBag)
        
        return output
    }
    
    private func fetchMissionList(type: MissionListFetchType) {
        switch self.missionListsceneType {
        case .ranking(let userName, _):
            self.useCase.fetchOtherUserMissionList(userName: userName)
        case .appJamTeam(_, let teamNumber):
            self.useCase.fetchAppjamMissionList(teamNumber: teamNumber, isCompleted: true)
        default:
            fetchMissionListByType(type: type)
        }
    }
    
    private func fetchMissionListByType(type: MissionListFetchType) {
        // 앱잼 모드 확인 전에는 일반/앱잼 여부를 판단할 수 없으므로 조회하지 않음.
        // 모드 응답 도착 시 bindOutput에서 다시 호출됨.
        guard let isAppjamMode else { return }

        guard isAppjamMode else {
            switch type {
            case .appjam:
                self.useCase.fetchAppjamMissionList(teamNumber: nil, isCompleted: nil)
            default:
                self.useCase.fetchMissionList(type: type)
            }
            return
        }

        switch type {
        case .all:
            self.useCase.fetchAppjamMissionList(teamNumber: nil, isCompleted: nil)
        case .complete:
            self.useCase.fetchAppjamMissionList(teamNumber: nil, isCompleted: true)
        case .incomplete:
            self.useCase.fetchAppjamMissionList(teamNumber: nil, isCompleted: false)
        case .appjam:
            self.useCase.fetchAppjamMissionList(teamNumber: nil, isCompleted: nil)
        }
    }
    
    private func fetchIsActiveGerationUser(type: MissionListFetchType) {
        guard case .default = self.missionListsceneType else { return }
        
        self.useCase.fetchIsActiveGenerationUser()
    }
    
    private func bindOutput(output: Output, cancelBag: CancelBag) {
        let fetchedMissionList = self.useCase.missionListModelsFetched
        let fetchedAppjamMissionList = self.useCase.appjamMissionListModelFetched
        
        fetchedMissionList.asDriver()
            .sink(receiveValue: { model in
                output.missionListModel = model
                output.isLoading = false
            })
            .store(in: self.cancelBag)
        
        fetchedAppjamMissionList.asDriver()
            .sink(receiveValue: { model in
                output.missionListModel = model.missions
                output.appjamInfo = model
                output.isLoading = false
            })
            .store(in: self.cancelBag)
        
        self.useCase
            .usersActiveGenerationInfo
            .asDriver()
            .sink { usersActivateGenerationStatus in
                output.usersActivateGenerationStatus = usersActivateGenerationStatus
                output.isLoading = false
            }.store(in: cancelBag)
        
        self.useCase.errorOccurred
            .asDriver()
            .sink { _ in
                output.needNetworkAlert.send()
                output.isLoading = false
            }.store(in: cancelBag)
    }
}
