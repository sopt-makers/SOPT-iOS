//
//  NotificationFeatureBuildable.swift
//  NotificationFeatureInterface
//
//  Created by Jae Hyun Lee on 5/27/25.
//  Copyright © 2025 SOPT-iOS. All rights reserved.
//

import UIKit

import Domain
import BaseFeatureDependency

public protocol NotificationFeatureBuildable {
    func makeNotificationList(coordinator: Coordinator) -> NotificationListPresentable
    func makeNotificationDetailVC(notificationId: String) -> NotificationDetailPresentable
    func makeOfficialNotificationDetailVC(notificationId: String, noticeId: String, isRead: Bool) -> OfficialNotificationDetailPresentable
    func makeCheckedMemberListVC(noticeId: String) -> UIViewController
    func makeImageZoomInVC(imageUrl: String) -> UIViewController
    func makeEmptyNotificationVC() -> EmptyNotificationPresentable
}
