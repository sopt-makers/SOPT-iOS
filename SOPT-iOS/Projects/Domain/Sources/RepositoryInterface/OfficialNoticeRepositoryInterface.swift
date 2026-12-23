//
//  OfficialNoticeRepositoryInterface.swift
//  Domain
//
//  Created by 이나연 on 12/19/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import Foundation

public protocol OfficialNoticeRepositoryInterface {
    func getCheckedMembers(noticeId: String) async throws -> NoticeCheckMembersModel
    func getNotificationDetail(noticeId: String) async throws -> OfficialNoticeDetailModel
}
