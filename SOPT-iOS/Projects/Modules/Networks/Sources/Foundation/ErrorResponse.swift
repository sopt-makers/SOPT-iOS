//
//  ErrorResponse.swift
//  Networks
//
//  Created by sejin on 12/26/23.
//  Copyright © 2023 SOPT-iOS. All rights reserved.
//

import Foundation

public struct ErrorResponse: Decodable, Equatable {
    public let success: Bool
    public let message: String
}

extension ErrorResponse {
    private enum CodingKeys: String, CodingKey {
        case success, message, responseMessage
    }

    /// 통합 서버는 message, 기존 서버는 responseMessage로 내려준다
    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        success = try values.decodeIfPresent(Bool.self, forKey: .success) ?? false
        message = try values.decodeIfPresent(String.self, forKey: .message)
            ?? values.decodeIfPresent(String.self, forKey: .responseMessage)
            ?? ""
    }
}
