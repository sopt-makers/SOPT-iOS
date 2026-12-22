//
//  OfficialNoticeDetailTransform.swift
//  Data
//
//  Created by 이나연 on 12/23/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import Foundation

import Domain
import Networks

extension OfficialNoticeDeetailResponseEntity {
    public func toDomain() -> OfficialNoticeDetailModel {
        return OfficialNoticeDetailModel(
            id: id,
            title: title,
            content: content,
            linkType: linkType,
            link: link,
            imageUrls: images
                .sorted { $0.displayOrder < $1.displayOrder }
                .map { $0.url },
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}
