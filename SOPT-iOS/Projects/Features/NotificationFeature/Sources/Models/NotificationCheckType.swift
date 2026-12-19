//
//  NotificationCheckType.swift
//  NotificationFeature
//
//  Created by 이나연 on 12/19/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import SwiftUI

import Core
import MDS

enum NotificationCheckType: CaseIterable {
    case unread
    case read
    
    var title: String {
        switch self {
        case .read: return "읽음"
        case .unread: return "안 읽음"
        }
    }
    
    var iconImage: Image {
        switch self {
        case .unread: return Image(uiImage: MDSIcon.userCheckFilled.image)
        case .read: return Image(uiImage: MDSIcon.userXFilled.image)
        }
    }
    
    var emptyMessage: String {
        switch self {
        case .unread: return I18N.Notification.emptyUnreadMembers
        case .read:   return I18N.Notification.emptyReadMembers
        }
    }
}
