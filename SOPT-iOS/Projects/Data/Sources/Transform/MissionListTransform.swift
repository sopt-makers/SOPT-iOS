//
//  MissionListTransform.swift
//  Data
//
//  Created by Junho Lee on 2022/12/20.
//  Copyright © 2022 SOPT-Stamp-iOS. All rights reserved.
//

import Foundation

import Domain
import Networks

public extension MissionListEntity {
    func toDomain() -> [MissionListModel] {
        self.map {
            /// 서버에서 내려오는 값 뒤에 개행문자가 있는 경우를 방지하여 개행문자를 제거한다.
            let title = $0.title.trimmingCharacters(in: .whitespacesAndNewlines)
            if let isComplete = $0.isCompleted {
                return .init(id: $0.id,
                             title: title,
                             level: $0.level,
                             isCompleted: isComplete,
                             ownerName: $0.ownerName,
                             profileImage: $0.profileImage?.first)
            } else {
                return .init(id: $0.id,
                             title: title,
                             level: $0.level,
                             isCompleted: $0.fetchTypeHandler ?? false,
                             ownerName: $0.ownerName,
                             profileImage: $0.profileImage?.first)
            }
        }
    }
}

extension SoptampReportUrlEntity {
    func toDomain() -> SoptampReportUrlModel {
        return SoptampReportUrlModel(reportUrl: reportUrl)
    }
}
