//
//  NotificationDetailUseCase.swift
//  NotificationFeature
//
//  Created by sejin on 2023/06/16.
//  Copyright © 2023 SOPT-iOS. All rights reserved.
//

import Foundation

public protocol NotificationDetailUseCase {
    func readNotification(notificationId: String) async throws -> Bool
    func getNotificationDetail(notificationId: String) async throws -> NotificationDetailModel
}

public class DefaultNotificationDetailUseCase {
  
    private let repository: NotificationDetailRepositoryInterface
  
    public init(repository: NotificationDetailRepositoryInterface) {
        self.repository = repository
    }
}

extension DefaultNotificationDetailUseCase: NotificationDetailUseCase {
    
    public func readNotification(notificationId: String) async throws -> Bool {
        try await repository.readNotification(notificationId: notificationId)
    }
    
    public func getNotificationDetail(notificationId: String) async throws -> NotificationDetailModel {
        try await repository.getNotificationDetail(notificationId: notificationId)
    }
}
