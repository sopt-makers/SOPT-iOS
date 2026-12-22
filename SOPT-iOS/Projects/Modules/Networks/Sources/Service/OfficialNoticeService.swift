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
    func getNotificationDetail(notificationId: String) async throws -> OfficialNoticeDeetailResponseEntity
}

extension DefaultOfficialNoticeService: OfficialNoticeService {
    public func getNotificationDetail(notificationId: String) async throws -> OfficialNoticeDeetailResponseEntity {
        try await requestObjectAsync(.getNoticeDetail(notificationId: notificationId))
    }
}
