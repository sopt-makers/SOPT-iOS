//
//  CheckedMemberListViewModel.swift
//  NotificationFeature
//
//  Created by 이나연 on 12/19/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import Foundation

import Core
import Domain

import BaseFeatureDependency
import NotificationFeatureInterface

final class CheckedMemberListViewModel: ObservableObject {
    
    // MARK: - Properties
    
    @Published private(set) var checkedMembers: NoticeCheckMembersModel?
    @Published var selectedFilter: NotificationCheckType = .unread
    
    private let useCase: OfficialNoticeUseCase
    private let notificationId: String
    private var latestRequestID = 0

    private var readCount: Int { checkedMembers?.readCount ?? 0 }
    private var unreadCount: Int { checkedMembers?.unreadCount ?? 0 }
    
    var isEmpty: Bool {
        checkedMembers != nil && displayedMembers.isEmpty
    }
    
    var displayedMembers: [NoticeCheckMemberModel] {
        switch selectedFilter {
        case .read:
            return checkedMembers?.readMembers ?? []
        case .unread:
            return checkedMembers?.unreadMembers ?? []
        }
    }
    
    // MARK: - init
    
    init(useCase: OfficialNoticeUseCase, notificationId: String) {
        self.useCase = useCase
        self.notificationId = notificationId
    }
    
    // MARK: - Outputs
    
    func count(for filter: NotificationCheckType) -> Int {
        switch filter {
        case .read:
            return readCount
        case .unread:
            return unreadCount
        }
    }
    
    // MARK: - Inputs
    
    @MainActor
    func fetchCheckedMembers() async {
        latestRequestID += 1
        let requestID = latestRequestID

        do {
            let result = try await useCase.getCheckedMembers(notificationId: notificationId)
            guard requestID == latestRequestID else { return }
            checkedMembers = result
        } catch is CancellationError {
            return
        } catch {
            guard requestID == latestRequestID else { return }
            ToastUtils.showMDSToast(type: .error, text: I18N.Default.networkError)
        }
    }
}
