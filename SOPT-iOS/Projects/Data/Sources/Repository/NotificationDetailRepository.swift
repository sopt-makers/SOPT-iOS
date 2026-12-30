//
//  NotificationDetailRepository.swift
//  NotificationFeature
//
//  Created by sejin on 2023/06/16.
//  Copyright © 2023 SOPT-iOS. All rights reserved.
//

import Domain
import Networks

public class NotificationDetailRepository {
    
    private let service: NotificationService
    
    public init(service: NotificationService) {
        self.service = service
    }
}

extension NotificationDetailRepository: NotificationDetailRepositoryInterface {
    public func readNotification(notificationId: String) async throws -> Bool {
        try await service.readNotificationAsync(notificationId: notificationId) == 200
    }
    
    public func getNotificationDetail(notificationId: String) async throws -> NotificationDetailModel {
        try await service.getNotificationDetailAsync(notificationId: notificationId).toDomain()
    }
}
