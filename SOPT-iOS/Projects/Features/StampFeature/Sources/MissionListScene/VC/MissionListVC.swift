//
//  MissionListVC.swift
//  PresentationTests
//
//  Created by Junho Lee on 2022/12/03.
//  Copyright © 2022 SOPT-Stamp-iOS. All rights reserved.
//

import UIKit

import Core
import Domain
import DSKit
import MDS

import Combine
import SnapKit
import Then

import StampFeatureInterface
import BaseFeatureDependency

public class MissionListVC: UIViewController {
    
    private var isAppJam: Bool = false

    // MARK: - Properties
    
    public var viewModel: MissionListViewModel
    public var sceneType: MissionListSceneType {
        return self.viewModel.missionListsceneType
    }
    private var isRouteFromTabBar: Bool = true
    private var cancelBag = CancelBag()
    
    private var missionTypeMenuSelected = CurrentValueSubject<MissionListFetchType, Never>(.all)
    private var viewWillAppear = PassthroughSubject<Void, Never>()
    private let swipeHandler = PassthroughSubject<Void, Never>()
    private let naviBackButtonTapped = PassthroughSubject<Void, Never>()
    private let partRankingButtonTapped = PassthroughSubject<RankingViewType, Never>()
    private let currentGenerationRankingButtonTapped = PassthroughSubject<RankingViewType, Never>()
    private let editButtonTapped = PassthroughSubject<Void, Never>()
    private let cellTapped = PassthroughSubject<(MissionListModel, String?), Never>()
    private let reportButtonTapped = PassthroughSubject<Void, Never>()
    private let appjamRankingButtonTapped = PassthroughSubject<Void, Never>()
    
    lazy var dataSource: UICollectionViewDiffableDataSource<MissionListSection, MissionListModel>! = nil
    
    private var usersActiveGenerationStatus: UsersActiveGenerationStatusViewResponse?
    private var appjamInfo: AppjamMissionListModel?

    // MARK: - UI Components

    lazy var naviBar: STNavigationBar = {
        switch sceneType {
        case .default:
            return STNavigationBar(type: .title)
                .setTitle(isAppJam ? I18N.MissionList.appjamMission : I18N.MissionList.allMission)
                .setTitleButtonMenu(menuItems: self.makeMenuItems())
                .addLeftButtonToTitleMenu()
        case .ranking(let username, _):
            return STNavigationBar(type: .titleWithLeftButton)
                .setTitle(username)
                .setRightButton(.none)
        case .appJamTeam(let teamName, _):
            return STNavigationBar(type: .titleWithLeftButton)
                .setTitle(teamName)
                .setRightButton(.none)
        }
    }()
    
    private func makeMenuItems() -> [UIAction] {
        var menuItems: [UIAction] = []
        var menus: [(String, MissionListFetchType)] = []

        menus = [
            (I18N.MissionList.allMission, MissionListFetchType.all),
            (I18N.MissionList.completeMission, MissionListFetchType.complete),
            (I18N.MissionList.uncompleteMission, MissionListFetchType.incomplete)
        ]
        if isAppJam {
            menus.append((I18N.MissionList.appjamMission, MissionListFetchType.appjam))
        }
        
        menus.forEach { [weak self] menuTitle, fetchType in
            menuItems.append(UIAction(title: menuTitle,
                                      handler: { [weak self] _ in
                self?.missionTypeMenuSelected.send(fetchType)
                self?.naviBar.setTitle(menuTitle)
            }))
        }
    
        return menuItems
    }

    private let sentenceContainerView = UIView().then {
        $0.layer.cornerRadius = 9
        $0.clipsToBounds = true
    }

    private lazy var sentenceLabel: UILabel = {
        let lb = UILabel()
        switch sceneType {
        case .ranking(_, let sentence):
            lb.text = sentence
        case .appJamTeam(let teamName, _):
            lb.text = "\(teamName)팀이 다같이 인증한 미션"
        default:
            break
        }
        lb.setTypography(Typography.label3,
                         textColor: SemanticColor.Fg.Neutral.bold)
        lb.numberOfLines = 2
        lb.textAlignment = .center
        lb.lineBreakMode = .byTruncatingTail
        return lb
    }()
    
    private lazy var missionListCollectionView: UICollectionView = {
        let cv = UICollectionView(frame: .zero, collectionViewLayout: self.createLayout())
        cv.showsVerticalScrollIndicator = true
        cv.backgroundColor = SemanticColor.Bg.Layer.basement
        cv.bounces = false
        return cv
    }()

    private lazy var appjamTeamInfoView: UIView = {
        let containerView = UIView()
        containerView.backgroundColor = SemanticColor.Bg.Neutral.ghost
        containerView.layer.cornerRadius = BaseRadius.Base.r8
        containerView.clipsToBounds = true
        return containerView
    }()

    private lazy var appjamTeamNameLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        return label
    }()

    private lazy var appjamDescriptionLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.numberOfLines = 2
        label.text = I18N.MissionList.appjamMissionNotice
        label.setTypography(Typography.label4,
                            textColor: SemanticColor.Fg.Neutral.subtle)
        return label
    }()
    
    private let missionListEmptyView = MissionListEmptyView()
    
    private let doubleFloatingButton = STDoubleFloatingButton()
    
    // TODO: - 디자인 답변 확인 필요
    private let singleFloatingButton = STSingleFloatingButton(
        frame: .zero,
        title: I18N.RankingList.appJamTeamStatusTitle,
        withImage: true,
        showBadge: true
    )
    
    // MARK: - View Life Cycle
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        self.setUI()
        self.setLayout()
        self.setDelegate()
        self.setGesture()
        self.registerCells()
        self.setDataSource()
        self.bindViews()
        self.bindViewModels()
    }
    
    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewWillAppear.send(())
        navigationController?.interactivePopGestureRecognizer?.delegate = self
    }
    
    init(
        viewModel: MissionListViewModel,
        isRouteFromTabBar: Bool
    ) {
        self.viewModel = viewModel
        self.isRouteFromTabBar = isRouteFromTabBar
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

// MARK: - UI & Layouts

extension MissionListVC {
    
    private func setUI() {
        self.navigationController?.isNavigationBarHidden = true
        self.view.backgroundColor = SemanticColor.Bg.Layer.basement

        switch sceneType {
        case .default:
            self.sentenceContainerView.backgroundColor = SemanticColor.Bg.Neutral.ghost
            self.missionListCollectionView.contentInset.bottom = 128
        case .ranking(_, let sentence):
            self.sentenceContainerView.backgroundColor = SemanticColor.Bg.Neutral.ghost
            if sentence.isEmpty { self.sentenceLabel.text = I18N.RankingList.noSentenceText }
            self.sentenceLabel.setTypography(Typography.label3, textColor: SemanticColor.Fg.Neutral.bold)
        case .appJamTeam:
            self.sentenceContainerView.backgroundColor = SemanticColor.Bg.Neutral.ghost
            self.sentenceLabel.setTypography(Typography.label3, textColor: SemanticColor.Fg.Neutral.bold)
        }
    }
    
    private func setLayout() {
        self.view.addSubviews(naviBar, missionListCollectionView)
        
        naviBar.snp.makeConstraints { make in
            make.leading.top.trailing.equalTo(view.safeAreaLayoutGuide)
        }
        naviBar.setLeftButtonHidden(isRouteFromTabBar)
        
        missionListCollectionView.snp.makeConstraints { make in
            make.top.equalTo(naviBar.snp.bottom).offset(20)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        
        switch sceneType {
        case .default:
            setFloatingButton(isAppJam: isAppJam)

        case .ranking:
            self.view.addSubview(sentenceContainerView)
            sentenceContainerView.addSubview(sentenceLabel)

            sentenceContainerView.snp.makeConstraints { make in
                make.top.equalTo(naviBar.snp.bottom).offset(10)
                make.leading.trailing.equalToSuperview().inset(20)
                make.height.equalTo(64)
            }

            sentenceLabel.snp.makeConstraints { make in
                make.leading.trailing.equalToSuperview().inset(16)
                make.top.bottom.equalToSuperview().inset(7)
            }

            missionListCollectionView.snp.remakeConstraints { make in
                make.top.equalTo(sentenceContainerView.snp.bottom).offset(16)
                make.leading.trailing.equalToSuperview()
                make.bottom.equalToSuperview()
            }

        case .appJamTeam:
            self.view.addSubview(sentenceContainerView)
            sentenceContainerView.addSubview(sentenceLabel)

            sentenceContainerView.snp.makeConstraints { make in
                make.top.equalTo(naviBar.snp.bottom).offset(10)
                make.leading.trailing.equalToSuperview().inset(20)
                make.height.equalTo(64)
            }

            sentenceLabel.snp.makeConstraints { make in
                make.leading.trailing.equalToSuperview().inset(16)
                make.top.bottom.equalToSuperview().inset(7)
            }

            missionListCollectionView.snp.remakeConstraints { make in
                make.top.equalTo(sentenceContainerView.snp.bottom).offset(16)
                make.leading.trailing.equalToSuperview()
                make.bottom.equalToSuperview()
            }
        }
    }

    private func setFloatingButton(isAppJam: Bool) {
        doubleFloatingButton.removeFromSuperview()
        singleFloatingButton.removeFromSuperview()

        if isAppJam {
            self.view.addSubview(self.singleFloatingButton)

            self.singleFloatingButton.snp.makeConstraints { make in
                make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-18)
                make.centerX.equalToSuperview()
            }
        } else {
            self.view.addSubview(self.doubleFloatingButton)

            self.doubleFloatingButton.snp.makeConstraints { make in
                make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-18)
                make.centerX.equalToSuperview()
            }
        }
    }
}

// MARK: - Methods

extension MissionListVC {
    private func bindViews() {
        naviBar.rightButtonTapped
            .asDriver()
            .withUnretained(self)
            .sink { owner, _ in
                owner.editButtonTapped.send(())
            }.store(in: self.cancelBag)
        
        naviBar.leftButtonTapped
            .withUnretained(self)
            .sink { owner, _ in
                owner.naviBackButtonTapped.send(())
            }.store(in: self.cancelBag)
        
        doubleFloatingButton.partButtonTapped
            .withUnretained(self)
            .sink { owner, _ in
                owner.partRankingButtonTapped.send(.partRanking)
            }.store(in: self.cancelBag)
        
        doubleFloatingButton.personalButtonTapped
            .withUnretained(self)
            .sink { owner, _ in
                guard let usersActiveGenerationStatus = owner.usersActiveGenerationStatus else { return }
                
                self.currentGenerationRankingButtonTapped.send(.currentGeneration(info: usersActiveGenerationStatus))
            }.store(in: self.cancelBag)
        
        singleFloatingButton.buttonTapped
            .withUnretained(self)
            .sink { owner, _ in
                self.appjamRankingButtonTapped.send(())
            }.store(in: self.cancelBag)
    }
    
    private func bindViewModels() {
        let input = MissionListViewModel.Input(
            viewDidLoad: Driver<Void>.just(()),
            viewWillAppear: viewWillAppear.asDriver(),
            missionTypeSelected: missionTypeMenuSelected,
            swipeHandler: swipeHandler.asDriver(),
            naviBackButtonTapped: naviBackButtonTapped.asDriver(),
            partRankingButtonTapped: partRankingButtonTapped,
            currentGenerationRankingButtonTapped: currentGenerationRankingButtonTapped,
            editButtonTapped: editButtonTapped.asDriver(),
            reportButtonTapped: reportButtonTapped.asDriver(),
            appjamRankingButtonTapped: appjamRankingButtonTapped.asDriver()
        )
        
        let output = self.viewModel.transform(from: input, cancelBag: self.cancelBag)
        
        naviBar.reportButtonTapped
            .withUnretained(self)
            .sink { owner, _ in
                owner.reportButtonTapped.send(())
            }.store(in: cancelBag)
        
        output.$missionListModel
            .compactMap { $0 }
            .sink { [weak self] model in
                self?.setCollectionView(model: model)
            }.store(in: self.cancelBag)
        
        output.$usersActivateGenerationStatus
            .compactMap { $0 }
            .sink { [weak self] generationStatus in
                guard generationStatus.status == .ACTIVE else { return }
                
                self?.usersActiveGenerationStatus = generationStatus
            }.store(in: self.cancelBag)
        
        output.needNetworkAlert
            .withUnretained(self)
            .sink { owner, _ in
                owner.showNetworkAlert()
            }.store(in: self.cancelBag)

        output.$isLoading
            .receive(on: DispatchQueue.main)
            .withUnretained(self)
            .sink { owner, isLoading in
                isLoading ? owner.showLoading() : owner.stopLoading()
            }.store(in: self.cancelBag)

        output.$appjamInfo
            .compactMap { $0 }
            .receive(on: DispatchQueue.main)
            .withUnretained(self)
            .sink { owner, appjamInfo in
                owner.appjamInfo = appjamInfo
                guard case .default = owner.sceneType else { return }
                owner.updateAppjamUI(with: appjamInfo)
            }.store(in: self.cancelBag)

        output.$isAppjamMode
            .compactMap { $0 }
            .receive(on: DispatchQueue.main)
            .withUnretained(self)
            .sink { owner, isAppjamMode in
                owner.updateAppJamMode(isAppjamMode)
            }.store(in: self.cancelBag)
    }

    private func updateAppJamMode(_ isAppJam: Bool) {
        guard case .default = sceneType, self.isAppJam != isAppJam else { return }
        self.isAppJam = isAppJam

        naviBar
            .setTitle(isAppJam ? I18N.MissionList.appjamMission : I18N.MissionList.allMission)
            .setTitleButtonMenu(menuItems: makeMenuItems())

        setFloatingButton(isAppJam: isAppJam)
    }

    private func updateAppjamUI(with appjamInfo: AppjamMissionListModel) {
        // 앱잼 참여자인 경우에만 팀명과 문구 표시
        guard appjamInfo.myTeamNumber != nil, let teamName = appjamInfo.teamName else { return }
        
        // 팀 이름 설정
        appjamTeamNameLabel.text = teamName
        appjamTeamNameLabel.setTypography(Typography.heading4, textColor: SemanticColor.Fg.Neutral.bold)
        
        // 레이아웃 추가
        if appjamTeamInfoView.superview == nil {
            self.view.addSubview(appjamTeamInfoView)
            appjamTeamInfoView.addSubview(appjamTeamNameLabel)
            appjamTeamInfoView.addSubview(appjamDescriptionLabel)
            
            appjamTeamInfoView.snp.makeConstraints { make in
                make.top.equalTo(naviBar.snp.bottom).offset(10)
                make.leading.trailing.equalToSuperview().inset(18)
            }

            appjamTeamNameLabel.snp.makeConstraints { make in
                make.top.equalToSuperview().offset(10)
                make.leading.trailing.equalToSuperview().inset(16)
            }

            appjamDescriptionLabel.snp.makeConstraints { make in
                make.top.equalTo(appjamTeamNameLabel.snp.bottom).offset(2)
                make.leading.trailing.equalToSuperview().inset(16)
                make.bottom.equalToSuperview().offset(-10)
            }
            
            missionListCollectionView.snp.remakeConstraints { make in
                make.top.equalTo(appjamTeamInfoView.snp.bottom).offset(16)
                make.leading.trailing.bottom.equalToSuperview()
            }
        }
    }
}

extension MissionListVC {
    
    private func setDelegate() {
        missionListCollectionView.delegate = self
    }
    
    private func setGesture() {
        self.setGesture(to: missionListCollectionView)
        self.setGesture(to: missionListEmptyView)
    }
    
    private func setGesture(to view: UIView) {
        let swipeGesture = UIPanGestureRecognizer(target: self, action: #selector(swipeBack(_:)))
        swipeGesture.delegate = self
        view.addGestureRecognizer(swipeGesture)
    }
    
    @objc
    private func swipeBack(_ sender: UIPanGestureRecognizer) {
        let velocity = sender.velocity(in: self.view)
        let velocityMinimum: CGFloat = 1000
        guard let navigation = self.navigationController else { return }
        let isScrollY: Bool = abs(velocity.x) > abs(velocity.y) + 200
        let isNotRootView = navigation.viewControllers.count >= 2
        if velocity.x >= velocityMinimum
            && isNotRootView
            && isScrollY {
            self.missionListCollectionView.isScrollEnabled = false
            swipeHandler.send(())
        }
    }
    
    private func registerCells() {
        MissionListCVC.register(target: missionListCollectionView)
    }
    
    private func setDataSource() {
        dataSource = UICollectionViewDiffableDataSource(collectionView: missionListCollectionView, cellProvider: { collectionView, indexPath, itemIdentifier in
            switch MissionListSection.type(indexPath.section) {
            case .sentence:
                guard let sentenceCell = collectionView.dequeueReusableCell(withReuseIdentifier: MissionListCVC.className, for: indexPath) as? MissionListCVC else { return UICollectionViewCell() }
                return sentenceCell
                
            case .missionList:
                guard let missionListCell = collectionView.dequeueReusableCell(withReuseIdentifier: MissionListCVC.className, for: indexPath) as? MissionListCVC else { return UICollectionViewCell() }
                let missionListModel = itemIdentifier
                missionListCell.initCellType = missionListModel.toCellType()
                missionListCell.setData(model: missionListModel)
                return missionListCell
            }
        })
    }
    
    func setCollectionView(model: [MissionListModel]) {
        if model.isEmpty {
            self.missionListCollectionView.isHidden = true
            self.missionListEmptyView.isHidden = false
            self.setEmptyView()
        } else {
            self.missionListCollectionView.isHidden = false
            self.missionListEmptyView.isHidden = true
            self.applySnapshot(model: model)
        }
    }
    
    private func setEmptyView() {
        missionListEmptyView.snp.removeConstraints()
        missionListEmptyView.removeFromSuperview()
        self.view.addSubviews(missionListEmptyView)
        missionListEmptyView.snp.makeConstraints { make in
            make.top.equalTo(naviBar.snp.bottom).offset(145)
            make.centerX.equalToSuperview()
            make.width.equalToSuperview()
            make.bottom.equalToSuperview().priority(.low)
        }
        bringRankingFloatingButtonToFront()
    }
    
    private func bringRankingFloatingButtonToFront() {
        self.view.subviews.forEach { view in
            if view == self.doubleFloatingButton {
                self.view.bringSubviewToFront(doubleFloatingButton)
            }
            
            if view == self.singleFloatingButton {
                self.view.bringSubviewToFront(singleFloatingButton)
            }
        }
    }
    
    private func applySnapshot(model: [MissionListModel]) {
        var snapshot = NSDiffableDataSourceSnapshot<MissionListSection, MissionListModel>()
        snapshot.appendSections([.sentence, .missionList])
        snapshot.appendItems(model, toSection: .missionList)
        dataSource.apply(snapshot, animatingDifferences: false)
        self.view.setNeedsLayout()
    }
    
    private func showNetworkAlert() {
        AlertUtils.presentNetworkAlertVC()
    }
}

// MARK: - UICollectionViewDelegate

extension MissionListVC: UICollectionViewDelegate {
    public func collectionView(_ collectionView: UICollectionView, shouldSelectItemAt indexPath: IndexPath) -> Bool {
        switch indexPath.section {
        case 0:
            return false
        case 1:
            switch self.sceneType {
            case .default:
                return true
            case .ranking:
                return true
            case .appJamTeam:
                return true
            }
        default:
            return false
        }
    }
    
    public func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        switch indexPath.section {
        case 0:
            return
        case 1:
            guard let tappedCell = collectionView.cellForItem(at: indexPath) as? MissionListCVC,
                  let model = tappedCell.model else { return }
            let userType = UserDefaultKeyList.CoreAuth.getUserType()

            let username = sceneType.isAppJamTeamView ? model.ownerName : sceneType.username
                
            if model.isCompleted {
                viewModel.onCellTap?(model, username)
                return
            }
            
            switch userType {
            case .active:
                if case .default = self.sceneType, isAppJam, appjamInfo?.myTeamNumber == nil {
                    showInactiveUserAlert()
                } else {
                    viewModel.onCellTap?(model, username)
                }
            case .inactive:
                // 비활동기수여도 앱잼 팀에 속해 있으면 앱잼 미션은 수행할 수 있다.
                if case .default = self.sceneType, isAppJam, appjamInfo?.myTeamNumber != nil {
                    viewModel.onCellTap?(model, username)
                } else {
                    showInactiveUserAlert()
                }
            case .visitor:
                showInactiveUserAlert()
            }

        default:
            return
        }
    }

    private func showInactiveUserAlert() {
        AlertUtils.presentAlertVC(
            type: .information(),
            title: I18N.MissionList.inactiveUserAlertTitle,
            description: I18N.MissionList.inactiveUserAlertDescription
        )
    }
}

extension MissionListVC: UIGestureRecognizerDelegate {
    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
}
