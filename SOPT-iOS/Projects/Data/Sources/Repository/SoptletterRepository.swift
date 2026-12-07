//
//  SoptletterRepository.swift
//  Data
//
//  Created by 강윤서 on 6/28/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import Core
import Domain
import Networks

public final class SoptletterRepository {
    private let soptletterService: SoptletterService

    public init(soptletterService: SoptletterService) {
        self.soptletterService = soptletterService
    }
}

extension SoptletterRepository: SoptletterRepositoryInterface {
    public func fetchDefaultTopic() async throws -> Domain.SoptletterItemModel {
        try await soptletterService.fetchDefaultTopic().toDomain()
    }
    
    public func fetchReportForm() async throws -> Domain.SoptletterReportFormModel {
        try await soptletterService.fetchReportForm().toDomain()
    }
    
    public func likeMessage(messageId: Int, topicId: Int) async throws {
        try await soptletterService.likeMessage(messageId: messageId, topicId: topicId)
    }
    
    public func unlikeMessage(messageId: Int, topicId: Int) async throws {
        try await soptletterService.unlikeMessage(messageId: messageId, topicId: topicId)
    }
    
    public func editMessage(messageId: Int, topicId: Int, content: String) async throws {
        try await soptletterService.editMessage(messageId: messageId, topicId: topicId, content: content)
    }
    
    public func deleteMessage(messageId: Int, topicId: Int) async throws {
        do {
            try await soptletterService.deleteMessage(messageId: messageId, topicId: topicId)
        } catch APIError.network(let statusCode, _) where statusCode == 404 {
            throw SoptletterError.notFound
        }
    }
    
    public func soptletterMessages(topicId: Int, cursor: Int?, size: Int?) async throws -> Domain.SoptletterItemModel {
        return try await soptletterService.soptletterMessages(topicId: topicId, cursor: cursor, size: size).toDomain()
    }
    
    public func writeMessage(topicId: Int, content: String) async throws {
        try await soptletterService.writeMessage(topicId: topicId, content: content)
    }
    
    public func fetchTopics() async throws -> SoptletterTopicListModel {
        return try await soptletterService.fetchTopics().toDomain()
    }
    
    public func fetchTopic(topicId: Int) async throws -> SoptletterTopicDetailModel {
        return try await soptletterService.fetchTopic(topicId: topicId).toDomain()
    }
    
    public func getSoptletterProfile() async throws -> SoptletterProfileModel{
        let result = try await soptletterService.getSoptletterProfile()
        UserDefaultKeyList.User.soptletterName = result.nickname
        return result.toDomain()
    }
    
    public func getSoptletterNickName()-> String? {
        return UserDefaultKeyList.User.soptletterName ?? nil
    }
    
    public func completeOnboarding() async throws {
        try await soptletterService.completeOnboarding()
    }
    
    public func soptletterMessage(messageId: Int, topicId: Int) async throws -> SoptletterDetailMessageModel {
        do {
            return try await soptletterService.soptletterMessage(messageId: messageId, topicId: topicId).toDomain()
        } catch APIError.network(let statusCode, _) where statusCode == 404 {
            throw SoptletterError.notFound
        }
    }
}
