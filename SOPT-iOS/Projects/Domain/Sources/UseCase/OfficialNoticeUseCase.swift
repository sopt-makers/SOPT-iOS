//
//  OfficialNoticeUseCase.swift
//  Domain
//
//  Created by 이나연 on 12/19/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import Foundation

public protocol OfficialNoticeUseCase {
    func getCheckedMembers(noticeId: String) async throws -> NoticeCheckMembersModel
    func getNotificationDetail(noticeId: String) async throws -> OfficialNoticeDetailModel
}

public class DefaultOfficialNoticeUseCase {
    
    private let repository: OfficialNoticeRepositoryInterface
    
    public init(repository: OfficialNoticeRepositoryInterface) {
        self.repository = repository
    }
}

extension DefaultOfficialNoticeUseCase: OfficialNoticeUseCase {
    
    public func getCheckedMembers(noticeId: String) async throws -> NoticeCheckMembersModel {
        try await repository.getCheckedMembers(noticeId: noticeId)
    }
    
    public func getNotificationDetail(noticeId: String) async throws -> OfficialNoticeDetailModel {
        try await repository.getNotificationDetail(noticeId: noticeId)
    }
}
