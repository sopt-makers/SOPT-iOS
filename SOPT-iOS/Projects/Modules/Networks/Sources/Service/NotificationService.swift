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
    func getNotificationDetail(notificationId: String) -> AnyPublisher<NotificationDetailEntity, Error>
    func getNotificationCheckedMemberListAsync(notificationId: String) async throws -> OfficialNoticeCheckMemeberResponseEntity
}

extension DefaultNotificationService: NotificationService {
    
    public func getNotificationList(page: Int) -> AnyPublisher<[NotificationListEntity], Error> {
        requestObjectInCombine(.getNotificationList(page: page))
    }
    
    public func readNotification(notificationId: String?) -> AnyPublisher<Int, Error> {
        requestObjectInCombineNoResult(.readNotification(notificationId: notificationId))
    }
    
    public func getNotificationDetail(notificationId: String) -> AnyPublisher<NotificationDetailEntity, Error> {
        requestObjectInCombine(.getNotificationDetail(notificationId: notificationId))
    }
    
    public func getNotificationCheckedMemberListAsync(notificationId: String) async throws -> OfficialNoticeCheckMemeberResponseEntity {
        try await requestObjectAsync(.getCheckedMemberList(notificationId: notificationId))
    }
}
