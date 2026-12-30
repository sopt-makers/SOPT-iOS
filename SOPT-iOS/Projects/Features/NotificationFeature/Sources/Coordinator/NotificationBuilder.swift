//
//  NotificationBuilder.swift
//  NotificationFeatureInterface
//
//  Created by Jae Hyun Lee on 5/27/25.
//  Copyright © 2025 SOPT-iOS. All rights reserved.
//

import UIKit

import Core
import Domain
import BaseFeatureDependency
@_exported import NotificationFeatureInterface

public
final class NotificationBuilder {
    @Injected public var notificationListRepository: NotificationListRepositoryInterface
    @Injected public var notificationDetailRepository: NotificationDetailRepositoryInterface
    @Injected public var officialNoticeRepository: OfficialNoticeRepositoryInterface
    
    public init() { }
}

extension NotificationBuilder: NotificationFeatureBuildable {
    public func makeNotificationList(coordinator: Coordinator) -> NotificationListPresentable {
        let useCase = DefaultNotificationListUseCase(repository: notificationListRepository)
        let vm = NotificationListViewModel(useCase: useCase, coordinator: coordinator)
        let vc = NotificationListVC(viewModel: vm)
        return (vc, vm)
    }
    
    public func makeNotificationDetailVC(notificationId: String) -> NotificationDetailPresentable {
        let useCase = DefaultNotificationDetailUseCase(repository: notificationDetailRepository)
        let viewModel = NotificationDetailViewModel(useCase: useCase, notificationId: notificationId)
        let notificationDetailVC = NotificationDetailVC(viewModel: viewModel)
        
        return (notificationDetailVC, viewModel)
    }
    
    public func makeOfficialNotificationDetailVC(notificationId: String, noticeId: String, isRead: Bool) -> OfficialNotificationDetailPresentable {
        let viewModel = OfficialNotificationDetailViewModel(
            officialNoticeUseCase: DefaultOfficialNoticeUseCase(repository: officialNoticeRepository),
            notificationDetailUseCase: DefaultNotificationDetailUseCase(repository: notificationDetailRepository),
            notificationId: notificationId,
            noticeId: noticeId,
            isRead: isRead
        )
        let officialNotificationDetailVC = OfficialNotificationDetailVC(rootView: OfficialNotificationDetailView(viewModel: viewModel))
        
        return (officialNotificationDetailVC, viewModel)
    }
    
    public func makeCheckedMemberListVC(noticeId: String) -> UIViewController {
        let useCase = DefaultOfficialNoticeUseCase(repository: officialNoticeRepository)
        let viewModel = CheckedMemberListViewModel(useCase: useCase, noticeId: noticeId)
        return CheckedMemberListVC(rootView: CheckedMemberListView(viewModel: viewModel))
    }
    
    public func makeEmptyNotificationVC() -> EmptyNotificationPresentable {
        let viewModel = EmptyNotificationViewModel()
        let emptyNotificationVC = EmptyNotificationVC(rootView: EmptyNotificationView(viewModel: viewModel), viewModel: viewModel)
        
        return (emptyNotificationVC, viewModel)
    }
    
    public func makeImageZoomInVC(imageUrl: String) -> UIViewController {
        let imageZoomInVC = ImageZoomInVC(imageUrl: imageUrl)
        imageZoomInVC.modalPresentationStyle = .overFullScreen
        imageZoomInVC.modalTransitionStyle = .crossDissolve
        return imageZoomInVC
    }
}
