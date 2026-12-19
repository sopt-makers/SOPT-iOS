//
//  OfficialNoticeCheckMemeberResponseEntity.swift
//  Networks
//
//  Created by 이나연 on 12/19/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import Foundation

public struct OfficialNoticeCheckMemeberResponseEntity: Decodable {
    public let readCount: Int
    public let unreadCount: Int
    public let readMembers: [ReadMemberResponseEntity]
    public let unreadMembers: [ReadMemberResponseEntity]
}

public struct ReadMemberResponseEntity: Decodable {
    public let userId: Int
    public let name: String
    public let profileImage: String
    public let part: String
}
