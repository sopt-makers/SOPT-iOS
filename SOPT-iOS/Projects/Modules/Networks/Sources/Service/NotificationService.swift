//
//  NotificationService.swift
//  Network
//
//  Created by sejin on 2023/09/09.
//  Copyright © 2023 SOPT-iOS. All rights reserved.
//

import Foundation
import Combine

import Moya

public typealias DefaultNotificationService = BaseService<NotificationAPI>

public protocol NotificationService {
    func getNotificationList(page: Int) -> AnyPublisher<[NotificationListEntity], Error>
    func readNotification(notificationId: String?) -> AnyPublisher<Int, Error>
    func readNotificationAsync(notificationId: String) async throws -> Int
    func getNotificationDetailAsync(notificationId: String) async throws -> NotificationDetailEntity
    func getNotificationCheckedMemberListAsync(notificationId: String) async throws -> OfficialNoticeCheckMemberResponseEntity
}

extension DefaultNotificationService: NotificationService {
    
    public func getNotificationList(page: Int) -> AnyPublisher<[NotificationListEntity], Error> {
        requestObjectInCombine(.getNotificationList(page: page))
    }
    
    public func readNotification(notificationId: String?) -> AnyPublisher<Int, Error> {
        requestObjectInCombineNoResult(.readNotification(notificationId: notificationId))
    }
    
    public func readNotificationAsync(notificationId: String) async throws -> Int {
        try await requestObjectAsyncNoResult(.readNotification(notificationId: notificationId))
    }
    
    public func getNotificationDetailAsync(notificationId: String) async throws -> NotificationDetailEntity {
        try await requestObjectAsync(.getNotificationDetail(notificationId: notificationId))
    }
    
    public func getNotificationCheckedMemberListAsync(notificationId: String) async throws -> OfficialNoticeCheckMemberResponseEntity {
        try await requestObjectAsync(.getCheckedMemberList(notificationId: notificationId))
    }
}
