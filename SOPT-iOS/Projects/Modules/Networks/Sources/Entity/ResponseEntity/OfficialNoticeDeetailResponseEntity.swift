//
//  OfficialNotificationDeetailResponseEntity.swift
//  Networks
//
//  Created by 이나연 on 12/23/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import Foundation

public struct OfficialNoticeDeetailResponseEntity: Decodable {
    public let id: Int
    public let title: String
    public let content: String
    public let linkType: String
    public let link: String
    public let images: [OfficialNoticeDetailImageResponseEntity]
    public let createdAt: String
    public let updatedAt: String
}

public struct OfficialNoticeDetailImageResponseEntity: Decodable {
    public let url: String
    public let displayOrder: Int
}
