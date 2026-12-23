//
//  NotificationListViewModel.swift
//  NotificationFeature
//
//  Created by sejin on 2023/06/14.
//  Copyright © 2023 SOPT-iOS. All rights reserved.
//

import Foundation
import Combine

import Core
import Domain
import BaseFeatureDependency

public class NotificationListViewModel: NotificationListViewModelType {
    
    // MARK: - Trigger
    
    public var onNaviBackButtonTap: (() -> Void)?
    public var onNotificationTap: ((String, NotificationDetailType) -> Void)?
    
    // MARK: - Properties
    
    private let coordinator: AnyCoordinatorObject
    private let useCase: NotificationListUseCase
    private var cancelBag = CancelBag()
    private let markAsReadRequest = PassthroughSubject<String, Never>()
    
    let filterList: [NotificationFilterType] = [.all, .officialNotice, .generalNotice, .news]
    var notifications: [NotificationListModel] = [] // 리스트 뷰에서 snapshot을 사용하기 때문에 중복된 모델이 있으면 안 된다.
    
    private var selectedCategory: NotificationFilterType = .all
    var page = 0
    var isPaging = false
    
    // MARK: - Inputs
    
    public struct Input {
        let viewDidLoad: Driver<Void>
        let requestNotifications: Driver<Void>
        let naviBackButtonTapped: Driver<Void>
        let cellTapped: Driver<Int>
        let readAllButtonTapped: Driver<Void>
        let categoryCellTapped: Driver<Int>
        let refreshRequest: Driver<Void>
    }
    
    // MARK: - Outputs
    
    public struct Output {
        var notificationList = PassthroughSubject<[NotificationListModel], Never>()
        var filterList = PassthroughSubject<[NotificationFilterType], Never>()
        var refreshLoading = PassthroughSubject<Bool, Never>()
        var isAllRead = PassthroughSubject<Bool, Never>()
        var isReadAllHidden = PassthroughSubject<Bool, Never>()
    }
    
    // MARK: - init
    
    public init(useCase: NotificationListUseCase, coordinator: Coordinator) {
        self.useCase = useCase
        self.coordinator = coordinator
    }
}

// MARK: - Methods

extension NotificationListViewModel {
    public func markAsRead(notificationId: String) {
        markAsReadRequest.send(notificationId)
    }
    
    public func transform(from input: Input, cancelBag: CancelBag) -> Output {
        let output = Output()
        self.bindOutput(output: output, cancelBag: cancelBag)
        
        input.viewDidLoad
            .withUnretained(self)
            .sink { owner, _ in
                output.filterList.send(owner.filterList)
                AmplitudeInstance.shared.trackWithUserType(event: .viewNotificationList)
            }.store(in: cancelBag)
        
        input.requestNotifications
            .withUnretained(self)
            .sink { owner, _ in
                owner.useCase.getNotificationList(page: owner.page)
            }.store(in: cancelBag)
        
        input.naviBackButtonTapped
            .withUnretained(self)
            .sink { owner, _ in
                owner.onNaviBackButtonTap?()
            }.store(in: cancelBag)
        
        input.cellTapped
            .withUnretained(self)
            .sink { owner, index in
                let filtered = owner.filterNotifications(owner.notifications, by: owner.selectedCategory)
                guard filtered.indices.contains(index) else { return }
                let notification = filtered[index]
                let isOfficial = owner.isOfficialNotice(notification)
                // noticeId가 null인 공식 공지는 일반 알림 상세로 보낸다.
                let notificationType: NotificationDetailType =
                    notification.noticeId.flatMap {
                        isOfficial ? .official(noticeId: $0, isRead: notification.isRead) : nil
                    } ?? .general
                
                owner.onNotificationTap?(notification.notificationId, notificationType)
                // 공식 공지 상세로 가는 경우는 "공지 확인하기"를 눌러야 읽음 처리된다.
                if case .general = notificationType {
                    owner.read(notificationId: notification.notificationId)
                }
                output.notificationList.send(owner.filterNotifications(owner.notifications, by: owner.selectedCategory))
                output.isAllRead.send(owner.isAllReadExceptOfficial)
                
                AmplitudeInstance.shared.track(eventType: .clickNotificationItem,
                                               eventProperties: [
                                                "notification_id": notification.notificationId,
                                                "send_timestamp": notification.createdAt,
                                                "contents": notification.content ?? "",
                                                "admin_category": notification.category ?? "",
                                                "title": notification.title
                                               ])
            }.store(in: cancelBag)
        
        input.readAllButtonTapped
            .throttle(for: 1, scheduler: DispatchQueue.main, latest: true)
            .withUnretained(self)
            .sink { owner, _ in
                owner.useCase.readAllNotifications()
                AmplitudeInstance.shared.trackWithUserType(event: .clickReadAll)
            }.store(in: cancelBag)
        
        input.categoryCellTapped
            .removeDuplicates()
            .withUnretained(self)
            .sink { owner, index in
                guard owner.filterList.indices.contains(index) else { return }
                owner.selectedCategory = owner.filterList[index]
                // 공식 공지는 일괄 읽음 처리 대상이 아니다.
                output.isReadAllHidden.send(owner.selectedCategory == .officialNotice)
                let filtered = owner.filterNotifications(owner.notifications, by: owner.selectedCategory)
                output.notificationList.send(filtered)
            }.store(in: cancelBag)
        
        input.refreshRequest
            .throttle(for: 1, scheduler: DispatchQueue.main, latest: true)
            .withUnretained(self)
            .sink { owner, _ in
                if !owner.isPaging {
                    owner.notifications.removeAll()
                    owner.page = 0
                    owner.useCase.getNotificationList(page: owner.page)
                    return
                }
                output.refreshLoading.send(false)
            }.store(in: cancelBag)
        
        return output
    }
    
    private func bindOutput(output: Output, cancelBag: CancelBag) {
        useCase.notificationList
            .asDriver()
            .withUnretained(self)
            .sink { owner, notificationList in
                owner.removeDuplicatesAndUpdateNotifications(contentsOf: notificationList)
                let filtered = owner.filterNotifications(owner.notifications, by: owner.selectedCategory)
                output.notificationList.send(filtered)
                output.isAllRead.send(owner.isAllReadExceptOfficial)
                owner.endPaging(isEmptyResponse: notificationList.isEmpty)

                output.refreshLoading.send(false)
            }.store(in: cancelBag)

        markAsReadRequest
            .withUnretained(self)
            .sink { owner, notificationId in
                owner.read(notificationId: notificationId)
                output.notificationList.send(owner.filterNotifications(owner.notifications, by: owner.selectedCategory))
                output.isAllRead.send(owner.isAllReadExceptOfficial)
            }.store(in: cancelBag)

        useCase.readSuccess
            .asDriver()
            .withUnretained(self)
            .sink { owner, readSuccess in
                print("모든 알림 읽음 처리: \(readSuccess)")
                if readSuccess {
                    owner.notifications = owner.notifications.map {
                        // 서버의 일괄 읽음 처리는 공식 공지를 제외한다.
                        guard !owner.isOfficialNotice($0) else { return $0 }
                        var notification = $0
                        notification.isRead = true
                        return notification
                    }
                    output.notificationList.send(owner.filterNotifications(owner.notifications, by: owner.selectedCategory))
                    output.isAllRead.send(true)
                }
            }.store(in: cancelBag)
    }
    
    private func removeDuplicatesAndUpdateNotifications(contentsOf notifications: [NotificationListModel]) {
        var incoming = notifications
        // TODO: 임시 Mock, 서버 연결하면서 제거
        #if DEBUG
        if page == 0 {
            incoming.insert(NotificationListModel(
                notificationId: "mock-official-1",
                userId: 1,
                title: "공식 공지 테스트",
                content: "공식 공지 본문 테스트입니다.",
                category: NotificationFilterType.officialNotice.serverKey,
                isRead: false,
                createdAt: "2026-11-19T10:00:00",
                noticeId: 1
            ), at: 0)
        }
        #endif
        let temp = self.notifications + incoming
        self.notifications = temp.uniqued()
    }
    
    func startPaging() {
        self.isPaging = true
        self.page += 1
    }
    
    private func endPaging(isEmptyResponse: Bool) {
        self.isPaging = false
        if isEmptyResponse && self.page > 0 {
            self.page -= 1
        }
    }
    
    private var isAllReadExceptOfficial: Bool {
        notifications.filter { !isOfficialNotice($0) }.allSatisfy { $0.isRead }
    }
    
    private func isOfficialNotice(_ notification: NotificationListModel) -> Bool {
        notification.category == NotificationFilterType.officialNotice.serverKey
    }
    
    private func read(notificationId: String) {
        guard let index = notifications.firstIndex(where: { $0.notificationId == notificationId }) else { return }
        notifications[index].isRead = true
    }
    
    private func filterNotifications(_ notifications: [NotificationListModel], by category: NotificationFilterType) -> [NotificationListModel] {
        switch category {
        case .all: return notifications
        case .officialNotice:
            return notifications.filter {
                guard let category = $0.category else { return false }
                return category == NotificationFilterType.officialNotice.serverKey
            }
        case .generalNotice:
            return notifications.filter {
                guard let category = $0.category else { return false }
                return category == NotificationFilterType.generalNotice.serverKey
            }
        case .news:
            return notifications.filter {
                guard let category = $0.category else { return false }
                return category == NotificationFilterType.news.serverKey
            }
        }
    }
}
