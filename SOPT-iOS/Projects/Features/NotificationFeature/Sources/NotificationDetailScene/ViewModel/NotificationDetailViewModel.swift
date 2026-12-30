//
//  NotificationDetailViewModel.swift
//  NotificationFeature
//
//  Created by sejin on 2023/06/16.
//  Copyright © 2023 SOPT-iOS. All rights reserved.
//

import Foundation
import Combine

import Core
import Domain

import BaseFeatureDependency
import NotificationFeatureInterface

public class NotificationDetailViewModel: NotificationDetailViewModelType {
    
    // MARK: - Trigger
    
    public var onShortCutButtonTap: ((ShortCutLink) -> Void)?

    // MARK: - Properties

    private let useCase: NotificationDetailUseCase
    private var cancelBag = CancelBag()
    
    private var notificationId: String
    private var notification: NotificationDetailModel?
  
    // MARK: - Inputs
    
    public struct Input {
        let viewDidLoad: Driver<Void>
        let shortCutButtonTap: Driver<Void>
    }
    
    // MARK: - Outputs
    
    public struct Output {
        var notification = PassthroughSubject<NotificationDetailModel, Never>()
    }
    
    // MARK: - init
  
    public init(useCase: NotificationDetailUseCase, notificationId: String) {
        self.useCase = useCase
        self.notificationId = notificationId
    }
}

// MARK: - Methods

extension NotificationDetailViewModel {
    public func transform(from input: Input, cancelBag: CancelBag) -> Output {
        let output = Output()
        input.viewDidLoad
            .withUnretained(self)
            .sink { owner, _ in
                Task { await owner.fetchNotificationDetail(output: output) }
                AmplitudeInstance.shared.trackWithUserType(event: .viewNotificationDetail)
            }.store(in: cancelBag)

        input.shortCutButtonTap
            .withUnretained(self)
            .sink { owner, _ in
                guard let shortCutLink = owner.makeShortCutLink() else { return }
                let notificationLinkType = owner.makeDeepLinkTypeLiteral(with: shortCutLink)
                
                owner.onShortCutButtonTap?(shortCutLink)
                owner.trackAmplitudeShortcutButtonTapped(with: owner.notificationId, notificationLinkType: notificationLinkType)
            }.store(in: cancelBag)

        return output
    }
  
    @MainActor
    private func fetchNotificationDetail(output: Output) async {
        do {
            let detail = try await useCase.getNotificationDetail(notificationId: notificationId)
            notification = detail
            output.notification.send(detail)
        } catch {
            print("NotificationDetail Error: \(error)")
            return
        }
        
        do {
            let readSuccess = try await useCase.readNotification(notificationId: notificationId)
            print("읽음 처리: \(readSuccess)")
        } catch {
            print("ReadNotification Error: \(error)")
        }
    }
    
    private func makeShortCutLink() -> ShortCutLink? {
        guard let notification else { return nil }
        
        if let webLink = notification.webLink, !webLink.isEmpty {
            return (url: webLink, isDeepLink: false)
        }
        
        if let deepLink = notification.deepLink, !deepLink.isEmpty {
            return (url: deepLink, isDeepLink: true)
        }
        
        return nil
    }
    
    private func trackAmplitudeShortcutButtonTapped(with notificationId: String, notificationLinkType: String) {
        AmplitudeInstance.shared
            .trackWithUserType(
                event: .clickLink,
                otherProperties: [
                    "notification_id": notificationId,
                    "notification_link_type" : notificationLinkType
                ]
            )
    }

    private func makeDeepLinkTypeLiteral(with shortCutLink: ShortCutLink) -> String {
        if shortCutLink.isDeepLink {
            return "deep_link"
        }
        return shortCutLink.url.isEmpty ? "none" : "web"
    }
}
