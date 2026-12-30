//
//  OfficialNoticeDetailModel.swift
//  Domain
//
//  Created by 이나연 on 12/23/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import Foundation

public struct OfficialNoticeDetailModel {
    public let id: Int
    public let title: String
    public let content: String
    public let linkType: String
    public let link: String
    public let imageUrls: [String]
    public let createdAt: String
    public let updatedAt: String

    public init(id: Int,
                title: String,
                content: String,
                linkType: String,
                link: String,
                imageUrls: [String],
                createdAt: String,
                updatedAt: String) {
        self.id = id
        self.title = title
        self.content = content
        self.linkType = linkType
        self.link = link
        self.imageUrls = imageUrls
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
