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
    
    private let notificationService: NotificationService
    private let officialNoticeService: OfficialNoticeService
    
    public init(
        notificationService: NotificationService,
        officialNoticeService: OfficialNoticeService
    ) {
        self.notificationService = notificationService
        self.officialNoticeService = officialNoticeService
    }
}

extension OfficialNoticeRepository: OfficialNoticeRepositoryInterface {
    public func getCheckedMembers(noticeId: String) async throws -> NoticeCheckMembersModel {
        try await notificationService.getNotificationCheckedMemberListAsync(noticeId: noticeId).toDomain()
    }
    
    public func getNotificationDetail(noticeId: String) async throws -> OfficialNoticeDetailModel {
        try await officialNoticeService.getNotificationDetail(noticeId: noticeId).toDomain()
    }
}
