//
//  BaseService.swift
//  Network
//
//  Created by 양수빈 on 2022/10/06.
//  Copyright © 2022 SOPT-Stamp-iOS. All rights reserved.
//

import Combine
import Foundation

import Core

import Alamofire
import Moya

open class BaseService<Target: TargetType> {
    
    typealias API = Target
    
    // MARK: - Properties
    
    var cancelBag = CancelBag()
    private var cancellable: Moya.Cancellable?
    
    private let interceptor: RequestInterceptor?
    private let plugins: [PluginType]
    
    lazy var provider = self.defaultProvider
    
    private lazy var defaultProvider: MoyaProvider<API> = {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 10
        configuration.timeoutIntervalForResource = 10
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        let sessionDelegate = BaseSessionDelegate()
        let session = Session(configuration: configuration, delegate: sessionDelegate, interceptor: interceptor)
        let provider = MoyaProvider<API>(
            endpointClosure: endpointClosure,
            session: session,
            plugins: plugins
        )
        return provider
    }()
    
    private lazy var testingProvider: MoyaProvider<API> = {
        let testingProvider = MoyaProvider<API>(endpointClosure: endpointClosure, stubClosure: MoyaProvider.immediatelyStub)
        return testingProvider
    }()
    
    private lazy var testingProviderWithError: MoyaProvider<API> = {
        let testingProvider = MoyaProvider<API>(endpointClosure: endpointClosureWithError, stubClosure: MoyaProvider.immediatelyStub)
        return testingProvider
    }()
    
    private let endpointClosure = { (target: API) -> Endpoint in
        let url = target.path.isEmpty ? target.baseURL.absoluteString : target.baseURL.appendingPathComponent(target.path).absoluteString

        var endpoint: Endpoint = Endpoint(url: url,
                                          sampleResponseClosure: {.networkResponse(200, target.sampleData)},
                                          method: target.method,
                                          task: target.task,
                                          httpHeaderFields: target.headers)
        return endpoint
    }
    
    private let endpointClosureWithError = { (target: API) -> Endpoint in
        let url = target.path.isEmpty ? target.baseURL.absoluteString : target.baseURL.appendingPathComponent(target.path).absoluteString
        
        var endpoint: Endpoint = Endpoint(url: url,
                                          sampleResponseClosure: {.networkResponse(400, target.sampleData)},
                                          method: target.method,
                                          task: target.task,
                                          httpHeaderFields: target.headers)
        return endpoint
    }
    
    // MARK: - Initializers
    
    public init(
        plugins: [PluginType],
        interceptor: RequestInterceptor? = nil
    ) {
        self.plugins = plugins
        self.interceptor = interceptor
    }
}

// MARK: - Providers

public extension BaseService {
    var `default`: BaseService {
        self.provider = self.defaultProvider
        return self
    }
    
    var test: BaseService {
        self.provider = self.testingProvider
        return self
    }
    
    var testWithError: BaseService {
        self.provider = self.testingProviderWithError
        return self
    }
}

// MARK: - MakeRequests

extension BaseService {
    func requestObjectInCombine<T: Decodable>(_ target: API) -> AnyPublisher<T, Error> {
        return Future { promise in
            self.provider.request(target) { response in
                switch response {
                case .success(let value):
                    promise(Result { try self.decodeAppResponse(value) })
                case .failure(let error):
                    promise(.failure(self.mapRequestError(error)))
                }
            }
        }.eraseToAnyPublisher()
    }
    
    func requestObjectWithNetworkErrorInCombine<T: Decodable>(_ target: API) -> AnyPublisher<T, Error> {
        requestObjectInCombine(target)
    }
    
    func opRequestObjectInCombine<T: Decodable>(_ target: API) -> AnyPublisher<T, Error> {
        return Future { promise in
            self.provider.request(target) { response in
                switch response {
                case .success(let value):
                    do {
                        let decoder = JSONDecoder()
                        let body = try decoder.decode(T.self, from: value.data)
                        promise(.success(body))
                    } catch let error {
                        promise(.failure(error))
                    }
                case .failure(let error):
                    // NOTE: 에러 메세지 받아서 보여주기 위함
                    if case MoyaError.underlying(let error, _) = error,
                       case AFError.requestRetryFailed(let retryError, _) = error,
                       let retryError = retryError as? APIError,
                       retryError == APIError.tokenReissuanceFailed {
                        promise(.failure(retryError))
                    } else {
                        do {
                            let decoder = JSONDecoder()
                            let errorData = try decoder.decode(OPErrorResponse.self, from: error.response?.data ?? Data())
                            throw OPAPIError.attendanceError(errorData)
                        } catch let error {
                            promise(.failure(error))
                        }
                    }
                }
            }
        }.eraseToAnyPublisher()
    }
    
    func requestObjectInCombineNoResult(_ target: API) -> AnyPublisher<Int, Error> {
        return Future { promise in
            self.provider.request(target) { response in
                switch response {
                case .success(let value):
                    promise(.success(value.statusCode))
                case .failure(let error):
                    promise(.failure(error))
                }
            }
        }.eraseToAnyPublisher()
    }
    
    func requestObject<T: Decodable>(_ target: API, completion: @escaping (Result<T?, Error>) -> Void) {
        provider.request(target) { response in
            switch response {
            case .success(let value):
                do {
                    let decoder = JSONDecoder()
                    let body = try decoder.decode(T.self, from: value.data)
                    completion(.success(body))
                } catch let error {
                    completion(.failure(error))
                }
            case .failure(let error):
                switch error {
                case .underlying(let error, _):
                    if error.asAFError?.isSessionTaskError ?? false {
                        
                    }
                default: break
                }
                completion(.failure(error))
            }
        }
    }
    
    func requestArray<T: Decodable>(_ target: API, completion: @escaping (Result<[T], Error>) -> Void) {
        provider.request(target) { response in
            switch response {
            case .success(let value):
                do {
                    let decoder = JSONDecoder()
                    let body = try decoder.decode([T].self, from: value.data)
                    completion(.success(body))
                } catch let error {
                    completion(.failure(error))
                }
            case .failure(let error):
                switch error {
                case .underlying(let error, _):
                    if error.asAFError?.isSessionTaskError ?? false {
                        
                    }
                default: break
                }
                completion(.failure(error))
            }
        }
    }
    
    func requestObjectWithNoResult(_ target: API, completion: @escaping (Result<Int?, Error>) -> Void) {
        provider.request(target) { response in
            switch response {
            case .success(let value):
                completion(.success(value.statusCode))
                
            case .failure(let error):
                switch error {
                case .underlying(let error, _):
                    if error.asAFError?.isSessionTaskError ?? false {
                        
                    }
                default: break
                }
                completion(.failure(error))
            }
        }
    }
    
    func requestObjectAsync<T: Decodable>(_ target: API) async throws -> T {
        try await withUnsafeThrowingContinuation { [weak self] continuation in
            guard let self else {
                continuation.resume(throwing: CancellationError())
                return
            }
            let cancellable = self.provider.request(target) { response in
                defer { self.cancellable = nil }
                
                switch response {
                case .success(let value):
                    continuation.resume(with: Result { try self.decodeAppResponse(value) })
                case .failure(let error):
                    continuation.resume(throwing: self.mapRequestError(error))
                }
            }
            self.cancellable = cancellable
        }
    }

    func requestObjectAsyncNoResult(_ target: API) async throws -> Int {
        try await withUnsafeThrowingContinuation { [weak self] continuation in
            guard let self else {
                continuation.resume(throwing: CancellationError())
                return
            }
            let cancellable = self.provider.request(target) { response in
                defer { self.cancellable = nil }

                switch response {
                case .success(let value):
                    continuation.resume(with: Result {
                        try self.validateAppResponse(value)
                        return value.statusCode
                    })
                case .failure(let error):
                    continuation.resume(throwing: self.mapRequestError(error))
                }
            }

            self.cancellable = cancellable
        }
    }
}

// MARK: - Response Handling

private extension BaseService {
    func validateAppResponse(_ response: Response) throws {
        guard !(200..<300 ~= response.statusCode) else { return }
        
        let body = try JSONDecoder().decode(ErrorResponse.self, from: response.data)
        throw APIError.network(statusCode: response.statusCode, response: body)
    }
    
    /// 공통 응답 형식에서 data만 꺼낸다
    func decodeAppResponse<T: Decodable>(_ response: Response) throws -> T {
        try validateAppResponse(response)
        return try JSONDecoder().decode(BaseEntity<T>.self, from: response.data).data
    }
    
    func mapRequestError(_ error: MoyaError) -> Error {
        if case .underlying(let underlyingError, _) = error,
           case AFError.requestRetryFailed(let retryError, _) = underlyingError,
           let retryError = retryError as? APIError,
           retryError == APIError.tokenReissuanceFailed {
            return retryError
        }
        
        if let response = error.response,
           let body = try? JSONDecoder().decode(ErrorResponse.self, from: response.data) {
            return APIError.network(statusCode: response.statusCode, response: body)
        }
        
        return error
    }
}
