//
//  PokeOnboardingVC.swift
//  PokeFeatureInterface
//
//  Created by Ian on 12/13/23.
//  Copyright © 2023 SOPT-iOS. All rights reserved.
//

import Combine
import UIKit

import BaseFeatureDependency
import Core
import Domain
import MDS

import SnapKit
import Then

public final class PokeOnboardingVC: UIViewController {
    // MARK: - Constants
    private enum Metric {
        static let navigationbarHeight = 44.f
        
        static let titleLabelTop = 16.f
        
        static let containerViewTop = 7.f
        static let containerViewLeadingTrailing = 20.f
        
        static let collectionViewHeight = 608.f
        
        static let pageIndicatorTop = 14.f
        static let pageIndicatorHeight = 8.f
        
        static let bottomDescriptionLabelTop = 24.f
        static let bottomDescriptionLabelBottom = 2.f
    }
    
    private enum Constant {
        static let numberOfSections = 1
        static let numberOfItemsPerRow = 2
        
        static let numberOfFooterDesciprionLines = 2
    }
    
    // MARK: - Views
    private let navigationBar = PokeOnboardingNavigationBar()
    
    private let scrollView = UIScrollView().then {
        $0.alwaysBounceVertical = true
        $0.showsVerticalScrollIndicator = false
        $0.showsHorizontalScrollIndicator = false
        $0.isScrollEnabled = true
    }
    
    private let scrollContainerView = UIView()
    
    // MARK: Title
    private let pokeTitleLabel = UILabel().then {
        $0.text = I18N.Poke.Onboarding.title
        $0.setTypography(Typography.title4, textColor: SemanticColor.Fg.Neutral.bold)
    }
    
    private lazy var collectionView = UICollectionView(
        frame: self.view.frame,
        collectionViewLayout: self.flowLayout
    ).then {
        $0.register(
            PokeOnboardingCollectionViewCell.self,
            forCellWithReuseIdentifier: PokeOnboardingCollectionViewCell.className
        )
        $0.dataSource = self
        $0.delegate = self
        $0.backgroundColor = .clear
        $0.showsHorizontalScrollIndicator = false
        $0.isPagingEnabled = true
    }
    
    private let flowLayout = PokeCarouselFlowLayout()
    
    private let contentFooterDescriptionLabel = UILabel().then {
        $0.text = I18N.Poke.Onboarding.footerPullToRefreshDescription
        $0.setTypography(Typography.label3, textColor: SemanticColor.Fg.Neutral.subtle, alignment: .center)
        $0.numberOfLines = Constant.numberOfFooterDesciprionLines
    }
    
    // MARK: Sections
    private let refreshControl = UIRefreshControl()
    private let pageIndicator = UIPageControl().then {
        $0.currentPage = 0
        $0.isUserInteractionEnabled = false
        $0.currentPageIndicatorTintColor = SemanticColor.Fg.Neutral.bold
        $0.pageIndicatorTintColor = SemanticColor.Fg.Neutral.ghost
    }
    
    // MARK: - Variables
    private let viewModel: PokeOnboardingViewModel
    private var contentModels: [PokeRandomUserInfoModel] = []
    private var currentPage = 0
    private var cancelBag = CancelBag()
    
    
    // MARK: Combine
    private let viewDidLoaded = PassthroughSubject<Void, Never>()
    private let pullToRefreshTriggered = PassthroughSubject<PokeRandomUserType, Never>()
    private let pokeButtonTapped = PassthroughSubject<PokeUserModel, Never>()
    private let avatarTapped = PassthroughSubject<PokeUserModel, Never>()
    private let messageCommandClicked = PassthroughSubject<PokeMessageModel, Never>()
    
    public init(viewModel: PokeOnboardingViewModel) {
        self.viewModel = viewModel
        
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

// MARK: - View Lifecycles
extension PokeOnboardingVC {
    public override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = SemanticColor.Bg.Layer.basement
        navigationController?.navigationBar.isHidden = true
        
        initializeViews()
        setupConstraints()
        setupRefreshControl()
        
        bindViewModels()
        viewDidLoaded.send(())
    }
    
    public override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        scrollView.layoutIfNeeded()
        scrollContainerView.layoutIfNeeded()
        
        scrollView.contentSize = self.scrollContainerView.frame.size
    }
    
    public override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        UserDefaultKeyList.User.isVisitedPokeMainView = true
    }
}

// MARK: - Configuring methods
extension PokeOnboardingVC {
    private func configure(with contentModels: [PokeRandomUserInfoModel]) {
        contentModels.forEach { newModel in
            if let index = self.contentModels.firstIndex(where: { $0.randomType == newModel.randomType }) {
                self.contentModels[index] = newModel
            } else {
                self.contentModels.append(newModel)
            }
        }

        pageIndicator.numberOfPages = self.contentModels.count
        collectionView.reloadData()
    }
}

// MARK: - Private methods
extension PokeOnboardingVC {
    private func initializeViews() {
        view.addSubviews(navigationBar, scrollView)
        
        scrollView.addSubview(scrollContainerView)
        
        scrollContainerView.addSubviews(
            pokeTitleLabel,
            collectionView,
            pageIndicator,
            contentFooterDescriptionLabel
        )
    }
    
    private func setupConstraints() {
        navigationBar.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview()
            $0.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            $0.height.equalTo(Metric.navigationbarHeight)
        }
        
        scrollView.snp.makeConstraints {
            $0.top.equalTo(navigationBar.snp.bottom).offset(Metric.titleLabelTop)
            $0.leading.trailing.bottom.equalToSuperview()
        }
        
        scrollContainerView.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.width.equalToSuperview()
            $0.bottom.equalTo(contentFooterDescriptionLabel.snp.bottom)
        }
        
        pokeTitleLabel.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.leading.trailing.equalToSuperview().inset(Metric.containerViewLeadingTrailing)
        }
        
        collectionView.snp.makeConstraints {
            $0.top.equalTo(pokeTitleLabel.snp.bottom).offset(Metric.containerViewTop)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(Metric.collectionViewHeight)
        }
        
        pageIndicator.snp.makeConstraints {
            $0.top.equalTo(collectionView.snp.bottom).offset(Metric.pageIndicatorTop)
            $0.centerX.equalToSuperview()
            $0.height.equalTo(Metric.pageIndicatorHeight)
        }
        
        contentFooterDescriptionLabel.snp.makeConstraints {
            $0.top.equalTo(pageIndicator.snp.bottom).offset(Metric.bottomDescriptionLabelTop)
            $0.centerX.equalToSuperview()
            $0.bottom.equalToSuperview().offset(-Metric.bottomDescriptionLabelBottom)
        }
    }
}

extension PokeOnboardingVC: UICollectionViewDelegateFlowLayout {
    public func scrollViewWillEndDragging(
        _ scrollView: UIScrollView,
        withVelocity velocity: CGPoint,
        targetContentOffset: UnsafeMutablePointer<CGPoint>
    ) {
        let pageWidth = self.flowLayout.itemSize.width + self.flowLayout.minimumLineSpacing
        guard pageWidth > 0, !self.contentModels.isEmpty else { return }
        
        let page = Int(round(targetContentOffset.pointee.x / pageWidth))
        self.currentPage = min(max(page, 0), self.contentModels.count - 1)
        self.pageIndicator.currentPage = self.currentPage
    }
}
extension PokeOnboardingVC: UICollectionViewDataSource {
    public func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.contentModels.count
    }
    
    public func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard
            let item = self.contentModels[safe: indexPath.item],
            let cell = collectionView
                .dequeueReusableCell(withReuseIdentifier: PokeOnboardingCollectionViewCell.className,
                                     for: indexPath
                ) as? PokeOnboardingCollectionViewCell
        else { return UICollectionViewCell() }
        
        cell.configure(with: item)
        
        cell.signalForAvatarClick()
            .withUnretained(self)
            .sink(receiveValue: { owner, userModel in
                owner.avatarTapped.send(userModel)
            }).store(in: cell.cancelBag)
        
        cell.signalForPokeButtonClick()
            .withUnretained(self)
            .sink(receiveValue: { owner, userModel in
                owner.pokeButtonTapped.send(userModel)
            }).store(in: cell.cancelBag)
        
        return cell
    }
}

// MARK: - ViewModel Methods
extension PokeOnboardingVC {
    private func bindViewModels() {
        let input = PokeOnboardingViewModel.Input(
            viewDidLoaded: self.viewDidLoaded.asDriver(),
            onNaviBackButtonTap: self.navigationBar.signalForClickLeftButton(),
            pullToRefreshTriggered: self.pullToRefreshTriggered.asDriver(),
            pokeButtonTapped: self.pokeButtonTapped.asDriver(),
            avatarTapped: self.avatarTapped.asDriver(),
            messageCommandClicked: self.messageCommandClicked.asDriver()
        )
        
        let output = self.viewModel.transform(from: input, cancelBag: self.cancelBag)
        
        output
            .randomAcquaintance
            .sink(receiveCompletion: { [weak self] _ in
                guard let self else { return }
                self.refreshControl.endRefreshing()
            }, receiveValue: { [weak self] randomUserInfoModels in
                guard let self else { return }
                self.refreshControl.endRefreshing()
                self.configure(with: randomUserInfoModels)
            }).store(in: self.cancelBag)
        
        output
            .pokedResult
            .withUnretained(self)
            .sink(receiveValue: { owner, pokedResult in
                let currentIndex = owner.currentPage
                guard owner.contentModels.count > currentIndex else { return }
                owner.contentModels[currentIndex].updateAfterPoked(with: pokedResult)
                owner.collectionView.reloadData()
            }).store(in: self.cancelBag)
    }
}

// MARK: - RefreshControl {
extension PokeOnboardingVC {
    private func setupRefreshControl() {
        self.scrollView.refreshControl = self.refreshControl
        
        self.refreshControl
            .publisher(for: .valueChanged)
            .debounce(for: 0.5, scheduler: RunLoop.main)
            .withUnretained(self)
            .sink(receiveValue: { owner, index in
                let currentIndex = owner.currentPage
                let currentModel = owner.contentModels[safe: currentIndex]?.randomType ?? .all
                owner.pullToRefreshTriggered.send(currentModel)
            }).store(in: self.cancelBag)
    }
}
