//
//  OfficialNoticeService.swift
//  Networks
//
//  Created by 이나연 on 12/23/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import Foundation

import Moya

public typealias DefaultOfficialNoticeService = BaseService<OfficialNoticeAPI>

public protocol OfficialNoticeService {
    func getNotificationDetail(noticeId: String) async throws -> OfficialNoticeDetailResponseEntity
}

extension DefaultOfficialNoticeService: OfficialNoticeService {
    public func getNotificationDetail(noticeId: String) async throws -> OfficialNoticeDetailResponseEntity {
        try await requestObjectAsync(.getNoticeDetail(noticeId: noticeId))
    }
}
