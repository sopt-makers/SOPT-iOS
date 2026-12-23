//
//  NotificationListPresentable.swift
//  NotificationFeatureInterface
//
//  Created by Junho Lee on 2023/06/21.
//  Copyright © 2023 SOPT-iOS. All rights reserved.
//

import UIKit

import BaseFeatureDependency
import Core
import Domain

public enum NotificationDetailType {
    case general
    case official(noticeId: Int, isRead: Bool)
}

public protocol NotificationListRoutingTrigger: AnyObject {
    var onNaviBackButtonTap: (() -> Void)? { get set }
    var onNotificationTap: ((_ notificationId: String, _ notificationType: NotificationDetailType) -> Void)? { get set }
    func markAsRead(notificationId: String)
}
public typealias NotificationListViewModelType = ViewModelType & NotificationListRoutingTrigger
public typealias NotificationListPresentable = (vc: UIViewController, vm: any NotificationListViewModelType)
