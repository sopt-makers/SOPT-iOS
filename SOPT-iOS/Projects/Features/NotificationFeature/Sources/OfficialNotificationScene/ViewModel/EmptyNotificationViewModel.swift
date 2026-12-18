//
//  EmptyNotificationViewModel.swift
//  NotificationFeature
//
//  Created by 이나연 on 12/19/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import Foundation

import Core
import Domain

import BaseFeatureDependency
import NotificationFeatureInterface

public final class EmptyNotificationViewModel: ObservableObject, EmptyNotificationRoutingTrigger {

    // MARK: - Trigger

    public var onBackToListTap: (() -> Void)?

    // MARK: - Action

    func backToListButtonTapped() {
        onBackToListTap?()
    }
}
