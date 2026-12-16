//
//  RankDetailEntity.swift
//  Network
//
//  Created by Junho Lee on 2023/04/11.
//  Copyright © 2023 SOPT-iOS. All rights reserved.
//

import Foundation

public struct RankDetailEntity: Codable {
    public let nickname: String
    public let profileMessage: String?
    public let userMissions: [UserMission]
}

public struct UserMission: Codable {
    public let id: Int
    public let title: String
    public let level: Int
    public let display: Bool
    public let profileImage: [String]?

    private enum CodingKeys: String, CodingKey {
        case id, title, level, display, profileImage
    }
}

extension UserMission {
    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decode(Int.self, forKey: .id)
        title = try values.decode(String.self, forKey: .title)
        level = try values.decode(Int.self, forKey: .level)
        display = try values.decode(Bool.self, forKey: .display)

        // 기존 서버: 문자열, 통합 서버: 배열
        if let url = try? values.decode(String.self, forKey: .profileImage) {
            profileImage = [url]
        } else {
            profileImage = try values.decodeIfPresent([String].self, forKey: .profileImage)
        }
    }
}
