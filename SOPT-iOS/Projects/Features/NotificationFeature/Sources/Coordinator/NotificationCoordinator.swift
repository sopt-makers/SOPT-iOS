//
//  NotificationCoordinator.swift
//  NotificationFeatureInterface
//
//  Created by Jae Hyun Lee on 5/27/25.
//  Copyright © 2025 SOPT-iOS. All rights reserved.
//

import UIKit

import BaseFeatureDependency
import NotificationFeatureInterface
import Domain
import Core

public protocol NotificationCoordinatorDelegate: AnyObject {
    func notificationCoordinator(_ coordinator: NotificationCoordinator, to destination: NotificationCoordinatorDestination)
}

public final class NotificationCoordinator: BaseCoordinator {
    
    // MARK: - Properties
    
    public weak var delegate: NotificationCoordinatorDelegate?

    private weak var navigationController: UINavigationController?
    private weak var notificationListVC: UIViewController?
    private let factory: NotificationFeatureBuildable
    
    // MARK: - Init
    
    public init(
        navigationController: UINavigationController,
        factory: NotificationFeatureBuildable
    ) {
        self.navigationController = navigationController
        self.factory = factory
        super.init()
    }
    
    // MARK: - Coordinator Life Cycle

    public override func start() {
        start(animated: true)
    }
    
    public func start(animated: Bool) {
        showNotificationList(animated: animated)
    }

    // MARK: - Navigation
    
    private func showNotificationList(animated: Bool) {
        var notificationList = factory.makeNotificationList(coordinator: self)
        
        notificationList.vm.onNaviBackButtonTap = { [weak self] in
            self?.navigationController?.popViewController(animated: true)
        }
        
        notificationList.vm.onNotificationTap = { [weak self] notificationId, notificationType in
            switch notificationType {
            case .general:
                self?.showNotificationDetail(notificationId: notificationId)
            case .official:
                self?.showOfficialNotificationDetail(notificationId: notificationId)
            }
            
        }
        
        notificationListVC = notificationList.vc
        navigationController?.pushViewController(notificationList.vc, animated: animated)
    }

    public func showNotificationDetail(notificationId: String) {
        var notificationDetail = factory.makeNotificationDetailVC(notificationId: notificationId)
        
        notificationDetail.vm.onShortCutButtonTap = { [weak self] link in
            guard let self else { return }
            let url = link.url
            let destination: NotificationCoordinatorDestination = link.isDeepLink ? .deepLink(url: url) : .webLink(url: url)
            self.delegate?.notificationCoordinator(self, to: destination)
        }
        
        navigationController?.pushViewController(notificationDetail.vc, animated: true)
    }
    
    public func showOfficialNotificationDetail(notificationId: String) {
        var officialNotificationDetail = factory.makeOfficialNotificationDetailVC(notificationId: notificationId)
        
        officialNotificationDetail.vm.onCheckedMemberListTap = { [weak self] in
            self?.showCheckedMemberList(notificationId: notificationId)
        }
        
        officialNotificationDetail.vm.onZoomInButtonTap = { [weak self] imageUrl in
            guard let self else { return }
            let view = self.factory.makeImageZoomInVC(imageUrl: imageUrl)
            self.navigationController?.present(view, animated: true)
        }
        
        navigationController?.pushViewController(officialNotificationDetail.vc, animated: true)
    }
    
    private func showCheckedMemberList(notificationId: String) {
        let checkedMemberList = factory.makeCheckedMemberListVC(notificationId: notificationId)
        navigationController?.pushViewController(checkedMemberList, animated: true)
    }
    
    public func showEmptyNotification() {
        var emptyNotification = factory.makeEmptyNotificationVC()
        
        emptyNotification.vm.onBackToListTap = { [weak self] in
            guard let self else { return }
            if let listVC = self.notificationListVC {
                self.navigationController?.popToViewController(listVC, animated: true)
            } else {
                self.navigationController?.popViewController(animated: true)
            }
        }
        
        navigationController?.pushViewController(emptyNotification.vc, animated: true)
    }
}
