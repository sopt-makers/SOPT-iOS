//
//  OfficialNoticeRepositoryInterface.swift
//  Domain
//
//  Created by 이나연 on 12/19/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import Foundation

public protocol OfficialNoticeRepositoryInterface {
    func getCheckedMembers(notificationId: String) async throws -> NoticeCheckMembersModel
    func getNotificationDetail(notificationId: String) async throws -> OfficialNoticeDetailModel
}
