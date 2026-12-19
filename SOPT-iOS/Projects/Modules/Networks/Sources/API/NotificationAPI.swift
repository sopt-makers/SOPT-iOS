//
//  NotificationAPI.swift
//  Network
//
//  Created by sejin on 2023/09/09.
//  Copyright © 2023 SOPT-iOS. All rights reserved.
//

import Foundation

import Moya

public enum NotificationAPI {
    case getNotificationList(page: Int)
    case readNotification(notificationId: String?)
    case getNotificationDetail(notificationId: String)
    case getCheckedMemberList(notificationId: String)
}

extension NotificationAPI: BaseAPI {
    public static var apiType: APIType = .notification
    
    public var path: String {
        switch self {
        case .getNotificationList:
            return "/notification/all"
        case .readNotification(let notificationId):
            guard let notificationId = notificationId else {
                #if DEV || PROD
                return "/notification"          // 기존 서버
                #else
                return "/notification/read"     // 통합 서버
                #endif
            }
            return "/notification/read/\(notificationId)"
        case .getNotificationDetail(let notificationId):
            return "/notification/detail/\(notificationId)"
        case .getCheckedMemberList(let notificationId):
            return "/official-notices/\(notificationId)/members"
        }
    }
    
    public var method: Moya.Method {
        switch self {
        case .readNotification:
            return .patch
        default:
            return .get
        }
    }
    
    public var task: Moya.Task {
        switch self {
        case .getNotificationList(let page):
            return .requestParameters(parameters: ["page": page, "size": 20], encoding: URLEncoding.queryString)
        default:
            return .requestPlain
        }
    }
}
