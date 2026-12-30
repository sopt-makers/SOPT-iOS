//
//  NotificationDetailRepositoryInterface.swift
//  NotificationFeature
//
//  Created by sejin on 2023/06/16.
//  Copyright © 2023 SOPT-iOS. All rights reserved.
//

import Foundation

public protocol NotificationDetailRepositoryInterface {
    func readNotification(notificationId: String) async throws -> Bool
    func getNotificationDetail(notificationId: String) async throws -> NotificationDetailModel
}
