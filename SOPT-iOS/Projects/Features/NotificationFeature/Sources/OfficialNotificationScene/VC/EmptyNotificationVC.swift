//
//  EmptyNotificationVC.swift
//  NotificationFeature
//
//  Created by 이나연 on 12/18/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import UIKit
import SwiftUI

import Core
import Domain
import MDS
import DSKit

import BaseFeatureDependency
import NotificationFeatureInterface

final class EmptyNotificationVC: UIViewController {
    
    // MARK: - UI Components
    private lazy var naviBar = OPNavigationBar(self, type: .oneLeftButton, ignoreLeftButtonAction: true)
        .addMiddleLabel(title: I18N.Notification.notification)

    private let hostingController: UIHostingController<EmptyNotificationView>
    private let viewModel: EmptyNotificationViewModel
    private let cancelBag = CancelBag()

    // MARK: - initialization

    init(
        rootView: EmptyNotificationView,
        viewModel: EmptyNotificationViewModel
    ) {
        self.hostingController = UIHostingController(rootView: rootView)
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    // MARK: - Life Cycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.addSubview(naviBar)
        addChild(hostingController)
        view.addSubview(hostingController.view)
        hostingController.didMove(toParent: self)
        view.backgroundColor = SemanticColor.Bg.Layer.basement
        bindNaviBar()

        naviBar.snp.makeConstraints { make in
            make.top.horizontalEdges.equalTo(view.safeAreaLayoutGuide)
        }
        hostingController.view.snp.makeConstraints { make in
            make.top.equalTo(naviBar.snp.bottom)
            make.horizontalEdges.bottom.equalToSuperview()
        }
    }
}

// MARK: - Methods

extension EmptyNotificationVC {
    private func bindNaviBar() {
        naviBar.leftButtonTapped
            .sink { [weak self] _ in
                self?.viewModel.backToListButtonTapped()
            }
            .store(in: cancelBag)
    }
}
