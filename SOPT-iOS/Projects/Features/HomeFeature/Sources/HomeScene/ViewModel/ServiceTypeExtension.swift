//
//  ServiceTypeExtension.swift
//  HomeFeature
//
//  Created by 강윤서 on 3/25/25.
//  Copyright © 2025 SOPT-iOS. All rights reserved.
//

import UIKit

import Core
import DSKit
import MDS

extension ServiceType {
    var icon: UIImage {
        switch self {
        case .officialHomepage:
            return DSKitAsset.Assets.imgHomepage.image
        case .project:
            let userType = UserDefaultKeyList.CoreAuth.getUserType()
            let icon: MDSIcon = userType == .visitor ? .folderFilled : .fileTextFilled
            return icon.image.withTintColor(SemanticColor.Fg.Neutral.subtle)
        case .member:
            return MDSIcon.userFilled.image.withTintColor(SemanticColor.Fg.Neutral.subtle)
        case .group:
            return MDSIcon.usersFilled.image.withTintColor(SemanticColor.Fg.Neutral.subtle)
        case .instagram:
            return MDSIcon.instagramBadgeFilled.image.withTintColor(SemanticColor.Fg.Neutral.subtle)
        case .coffeechat:
            return DSKitAsset.Assets.icCoffeechat.image
        case .youtube:
            return MDSIcon.youtubeFilled.image.withTintColor(SemanticColor.Fg.Neutral.default)
        default:
            return UIImage()
        }
    }
    
    /// 메인 서비스 카드에 표시할 크기. MDS 아이콘은 여백 없는 24pt 원본이라 크기를 지정합니다.
    var iconSize: CGFloat {
        switch self {
        case .project, .member, .group:
            return 32
        case .youtube:
            return 24
        default:
            return 40
        }
    }
    
    var title: String {
        switch self {
        case .officialHomepage:
            return I18N.Home.MainProduct.homePage
        case .project:
            return I18N.Home.MainProduct.project
        case .member:
            return I18N.Home.MainProduct.member
        case .group:
            return I18N.Home.MainProduct.groupAndStudy
        case .instagram:
            return I18N.Home.MainProduct.instagram
        case .coffeechat:
            return I18N.Home.MainProduct.coffeechat
        case .youtube:
            return I18N.Home.SocialLink.youtube
        default:
            return ""
        }
    }
}
