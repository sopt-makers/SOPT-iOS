//
//  EmptyNotificationPresentable.swift
//  NotificationFeatureInterface
//
//  Created by 이나연 on 12/19/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import UIKit

import BaseFeatureDependency
import Core
import Domain

public protocol EmptyNotificationRoutingTrigger {
    var onBackToListTap: (() -> Void)? { get set }
}

public typealias EmptyNotificationPresentable = (vc: UIViewController, vm: any EmptyNotificationRoutingTrigger)
