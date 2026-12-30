//
//  OfficialNotificationDetailViewModel.swift
//  NotificationFeature
//
//  Created by 이나연 on 11/19/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import Foundation

import Core
import Domain

import BaseFeatureDependency
import NotificationFeatureInterface

public class OfficialNotificationDetailViewModel: ObservableObject, OfficialNotificationDetailRoutingTrigger {

    // MARK: - Properties
    @Published private(set) var noticeDetail: OfficialNoticeDetailModel?
    @Published private(set) var isChecked = false
    
    var createdDateText: String {
        guard let createdAt = noticeDetail?.createdAt else { return "" }
        return DateFormatManager.shared.serverTimeToString(
            createdAt,
            from: .dateTimeWithDot,
            to: .isoWithoutMillis
        )
    }
    
    var linkTitle: String {
        guard let detail = noticeDetail else { return "" }
        return isDeepLink(detail) ? "관련 화면 바로가기" : detail.link
    }
    
    private let officialNoticeUseCase: OfficialNoticeUseCase
    private let notificationDetailUseCase: NotificationDetailUseCase
    private let notificationId: String
    private let noticeId: String

    // MARK: - Trigger
    
    public var onCheckSuccess: (() -> Void)?
    public var onLinkButtonTap: ((NotificationFeatureInterface.ShortCutLink) -> Void)?
    public var onCheckedMemberListTap: (() -> Void)?
    public var onZoomInButtonTap: ((String) -> Void)?
    
    // MARK: Init
    init (
        officialNoticeUseCase: OfficialNoticeUseCase,
        notificationDetailUseCase: NotificationDetailUseCase,
        notificationId: String,
        noticeId: String,
        isRead: Bool
    ) {
        self.officialNoticeUseCase = officialNoticeUseCase
        self.notificationDetailUseCase = notificationDetailUseCase
        self.notificationId = notificationId
        self.noticeId = noticeId
        self.isChecked = isRead
    }

    // MARK: - Inputs
    
    @MainActor
    func fetchNotificationDetail() async {
        if !noticeId.isEmpty {
            noticeDetail = OfficialNoticeDetailModel(id: 1, title: "딥링크 테스트", content: "본문", linkType: "APP", link: "home/poke/notification-list",
                                                     imageUrls: [], createdAt: "2026-10-31T18:00:00", updatedAt: "2026-10-31T18:00:00")
            return
        }
        do {
            let result = try await officialNoticeUseCase.getNotificationDetail(noticeId: noticeId)
            noticeDetail = result
        } catch {
            ToastUtils.showMDSToast(type: .error, text: I18N.Default.networkError)
        }
    }
    
    func linkButtonTapped() {
        guard let detail = noticeDetail, !detail.link.isEmpty else { return }
        onLinkButtonTap?((url: detail.link, isDeepLink: isDeepLink(detail)))
    }
    
    @MainActor
    func checkButtonTapped() async {
        do {
            isChecked = try await notificationDetailUseCase.readNotification(notificationId: notificationId)
            if isChecked {
                onCheckSuccess?()
            }
        } catch {
            ToastUtils.showMDSToast(type: .error, text: I18N.Default.networkError)
        }
    }
    
    private func isDeepLink(_ detail: OfficialNoticeDetailModel) -> Bool {
        detail.linkType == "APP"
    }
}
