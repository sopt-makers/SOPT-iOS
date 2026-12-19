//
//  OfficialNoticeCheckMemberResponseEntity.swift
//  Networks
//
//  Created by 이나연 on 12/19/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import Foundation

public struct OfficialNoticeCheckMemberResponseEntity: Decodable {
    public let readCount: Int
    public let unreadCount: Int
    public let readMembers: [NoticeCheckMemberResponseEntity]
    public let unreadMembers: [NoticeCheckMemberResponseEntity]
}

public struct NoticeCheckMemberResponseEntity: Decodable {
    public let userId: Int
    public let name: String
    public let profileImage: String
    public let part: String
}
