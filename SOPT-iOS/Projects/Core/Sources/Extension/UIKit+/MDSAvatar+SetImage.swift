//
//  MDSAvatar+SetImage.swift
//  Core
//
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import UIKit

import MDS

public extension MDSAvatar {
    func setImage(with urlString: String) {
        // 로더 크기가 0이면 다운샘플링에 실패하므로 아바타 크기를 지정합니다.
        let loader = UIImageView(frame: CGRect(origin: .zero, size: intrinsicContentSize))
        loader.setImage(with: urlString) { [weak self] image in
            self?.image = image
        }
    }
}
