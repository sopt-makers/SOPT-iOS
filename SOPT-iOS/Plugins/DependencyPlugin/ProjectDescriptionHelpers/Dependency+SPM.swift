//
//  Dependency-SPM.swift
//  Config
//
//  Created by sejin on 2022/10/02.
//

import ProjectDescription

public extension TargetDependency {
    enum SPM {}
    enum Carthage {}
}

public extension TargetDependency.SPM {
    static let Alamofire = TargetDependency.external(name: "Alamofire")
    static let SnapKit = TargetDependency.external(name: "SnapKit")
    static let Then = TargetDependency.external(name: "Then")
    static let Kingfisher = TargetDependency.external(name: "Kingfisher")
    static let Moya = TargetDependency.external(name: "Moya")
    static let CombineMoya = TargetDependency.external(name: "CombineMoya")
    static let lottie = TargetDependency.external(name: "Lottie")
    static let Amplitude = TargetDependency.external(name: "AmplitudeSwift")
    static let FirebaseRemoteConfig = TargetDependency.external(name: "FirebaseRemoteConfig")
    static let FirebaseCore = TargetDependency.external(name: "FirebaseCore")
    static let FirebaseCrashlytics = TargetDependency.external(name: "FirebaseCrashlytics")
    static let FirebaseAnalytics = TargetDependency.external(name: "FirebaseAnalytics")
    static let GoogleSignIn = TargetDependency.external(name: "GoogleSignIn")
    static let MDS = TargetDependency.external(name: "MDS")
    static let NectoSDK = TargetDependency.external(name: "NectoSDK")
    static let NectoProcessMetricPlugin = TargetDependency.external(name: "NectoProcessMetricPlugin")
    static let NectoURLSessionCapturePlugin = TargetDependency.external(name: "NectoURLSessionCapturePlugin")
    static let NectoUIControlPlugin = TargetDependency.external(name: "NectoUIControlPlugin")
}
