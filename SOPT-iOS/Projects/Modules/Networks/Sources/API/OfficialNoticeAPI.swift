//
//  OfficialNoticeAPI.swift
//  Networks
//
//  Created by 이나연 on 12/19/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import Foundation

import Alamofire
import Moya

/// NOTE: 어드민에서 관리, OperationURL로 사용되는 API라서 따로 분리

public enum OfficialNoticeAPI {
    case getNoticeDetail(notificationId: String)
}

extension OfficialNoticeAPI: BaseAPI {
    public static var apiType: APIType = .officialNotice
    
    public var path: String {
        switch self {
        case .getNoticeDetail(let notificationId):
            return "/notices/\(notificationId)"
        }
    }
    
    public var method: Moya.Method {
        .get
    }
    
    public var task: Moya.Task {
        return .requestPlain
    }
}
