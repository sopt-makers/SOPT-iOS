//
//  NoticeCheckMemberModel.swift
//  Domain
//
//  Created by 이나연 on 12/19/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import Foundation

public struct NoticeCheckMembersModel {
    public let readCount: Int
    public let unreadCount: Int
    public let readMembers: [NoticeCheckMemberModel]
    public let unreadMembers: [NoticeCheckMemberModel]
    
    public init(readCount: Int,
                unreadCount: Int,
                readMembers: [NoticeCheckMemberModel],
                unreadMembers: [NoticeCheckMemberModel]) {
        self.readCount = readCount
        self.unreadCount = unreadCount
        self.readMembers = readMembers
        self.unreadMembers = unreadMembers
    }
}

public struct NoticeCheckMemberModel: Hashable, Identifiable {
    public let userId: Int
    public let name: String
    public let profileImage: String
    public let part: String
    
    public var id: Int { userId }
    
    public init(userId: Int, name: String, profileImage: String, part: String) {
        self.userId = userId
        self.name = name
        self.profileImage = profileImage
        self.part = part
    }
}
