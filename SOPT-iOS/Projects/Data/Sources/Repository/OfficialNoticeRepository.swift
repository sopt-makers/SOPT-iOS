//
//  OfficialNoticeRepository.swift
//  Data
//
//  Created by 이나연 on 12/19/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import Foundation

import Domain
import Networks

public class OfficialNoticeRepository {
    
    private let service: NotificationService
    
    public init(service: NotificationService) {
        self.service = service
    }
}

extension OfficialNoticeRepository: OfficialNoticeRepositoryInterface {
    public func getCheckedMembers(notificationId: String) async throws -> NoticeCheckMembersModel {
        try await service.getNotificationCheckedMemberListAsync(notificationId: notificationId).toDomain()
    }
}
