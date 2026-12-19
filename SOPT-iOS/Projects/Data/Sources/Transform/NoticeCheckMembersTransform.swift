//
//  NoticeCheckMembersTransform.swift
//  Data
//
//  Created by 이나연 on 12/19/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import Foundation

import Domain
import Networks

extension OfficialNoticeCheckMemberResponseEntity {
    public func toDomain() -> NoticeCheckMembersModel {
        return NoticeCheckMembersModel(
            readCount: readCount,
            unreadCount: unreadCount,
            readMembers: readMembers.map { $0.toDomain() },
            unreadMembers: unreadMembers.map { $0.toDomain() }
        )
    }
}

extension NoticeCheckMemberResponseEntity {
    public func toDomain() -> NoticeCheckMemberModel {
        return NoticeCheckMemberModel(
            userId: userId,
            name: name,
            profileImage: profileImage,
            part: part
        )
    }
}
