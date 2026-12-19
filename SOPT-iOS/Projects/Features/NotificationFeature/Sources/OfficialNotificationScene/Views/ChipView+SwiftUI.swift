//
//  ChipView+SwiftUI.swift
//  NotificationFeature
//
//  Created by 이나연 on 12/18/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import SwiftUI
import UIKit

import MDS

struct MDSChipView: UIViewRepresentable {

    // MARK: - Properties

    let title: String
    var size: MDSChip.Size = .small
    var type: MDSChip.ChipType = .solid
    var prefixIcon: MDSIcon? = nil
    var suffixIcon: MDSIcon? = nil
    let isSelected: Bool
    let action: () -> Void

    // MARK: - UIViewRepresentable

    func makeUIView(context: Context) -> MDSChip {
        MDSChip(size: size, type: type)
    }

    func updateUIView(_ chip: MDSChip, context: Context) {
        chip.chipTitle = title
        chip.prefixIcon = prefixIcon
        chip.suffixIcon = suffixIcon
        chip.isSelected = isSelected
        chip.isEnabled = context.environment.isEnabled

        let tapAction = UIAction(identifier: .init("ChipView.tap")) { _ in action() }
        chip.addAction(tapAction, for: .touchUpInside)
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: MDSChip, context: Context) -> CGSize? {
        uiView.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize)
    }
}
