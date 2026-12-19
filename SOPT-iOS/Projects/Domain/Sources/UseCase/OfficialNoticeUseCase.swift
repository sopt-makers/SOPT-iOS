//
//  OfficialNoticeUseCase.swift
//  Domain
//
//  Created by 이나연 on 12/19/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import Foundation

public protocol OfficialNoticeUseCase {
    func getCheckedMembers(notificationId: String) async throws -> NoticeCheckMembersModel
}

public class DefaultOfficialNoticeUseCase {
    
    private let repository: OfficialNoticeRepositoryInterface
    
    public init(repository: OfficialNoticeRepositoryInterface) {
        self.repository = repository
    }
}

extension DefaultOfficialNoticeUseCase: OfficialNoticeUseCase {
    
    public func getCheckedMembers(notificationId: String) async throws -> NoticeCheckMembersModel {
        try await repository.getCheckedMembers(notificationId: notificationId)
    }
}
