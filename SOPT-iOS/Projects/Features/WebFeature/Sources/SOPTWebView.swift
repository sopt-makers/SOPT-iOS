//
//  SOPTWebView.swift
//  BaseFeatureDependency
//
//  Created by Ian on 11/30/23.
//  Copyright © 2023 SOPT-iOS. All rights reserved.
//

import Core
import MDS
import DSKit

import UIKit
import WebKit

import SnapKit
import Then

public protocol SOPTWebViewControllable: AnyObject {
    var vc: UIViewController { get }
    var webView: WKWebView { get }
}

public final class SOPTWebView: UIViewController, SOPTWebViewControllable {
    private enum Metric {
        static let navigationBarHeight = 44.f
    }
    
    private lazy var navigationBar = WebViewNavigationBar(frame: self.view.frame)
    public let webView: WKWebView
    public var vc: UIViewController { self }
    public var onClose: (() -> Void)?
    private let downloadManager: WKDownloadManager
    private let customSchemeHandler = CustomSchemeHandler()
    private let startURL: URL
    
    // MARK: Variables
    private let cancelbag = CancelBag()
    private var barrier = false
    
    public init(
        config: WebViewConfig = WebViewConfig(),
        startWith url: URL,
        downloadManager: WKDownloadManager = .default
    ) {
        self.startURL = url
        
        let configuration = WKWebViewConfiguration().then {
            $0.allowsInlineMediaPlayback = config.allowsInlineMediaPlayback
            $0.mediaTypesRequiringUserActionForPlayback = config.mediaTypesRequiringUserActionForPlayback
        }
        
        // refreshToken
        if !self.barrier,
           let refreshToken = UserDefaultKeyList.CoreAuth.refreshToken,
           let cookie = HTTPCookie(properties: [
            HTTPCookiePropertyKey.domain: "." + (url.rootDomain ?? "sopt.org"),
            HTTPCookiePropertyKey.name: "Refresh-Token",
            HTTPCookiePropertyKey.path: "/",
            HTTPCookiePropertyKey.value: refreshToken,
            HTTPCookiePropertyKey.secure: "TRUE",
            HTTPCookiePropertyKey.expires: Date().addingTimeInterval(60 * 60 * 24 * 14)
           ]) {
            configuration.websiteDataStore.httpCookieStore.setCookie(cookie)
        }
        
        if let accessToken = UserDefaultKeyList.CoreAuth.accessToken {
            let escaped = accessToken.replacingOccurrences(of: "\"", with: "\\\"")
            let script = WKUserScript(
                source: "localStorage.setItem(\"serviceAccessToken\", \"\(escaped)\");",
                injectionTime: .atDocumentStart,
                forMainFrameOnly: true
            )
            configuration.userContentController.addUserScript(script)
        }
        
        self.webView = WKWebView(frame: .zero, configuration: configuration).then {
            $0.allowsBackForwardNavigationGestures = config.allowsBackForwardNavigationGestures
            $0.customUserAgent = "SOPT-iOS"
            $0.isOpaque = true
            $0.backgroundColor = SemanticColor.Bg.Layer.basement
            $0.scrollView.backgroundColor = SemanticColor.Bg.Layer.basement
            if #available(iOS 15.0, *) {
                $0.underPageBackgroundColor = SemanticColor.Bg.Layer.basement
            }
            $0.alpha = 0

            #if DEBUG || QA
            if #available(iOS 16.4, *) {
                $0.isInspectable = true
            }
            #endif
        }
        self.downloadManager = downloadManager
        super.init(nibName: nil, bundle: nil)
    }
    
    public required init?(coder: NSCoder) {
        fatalError("coder initializer doesn't implemented.")
    }
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.backgroundColor = SemanticColor.Bg.Layer.basement
        
        downloadManager.webVC = self
        self.initializeViews()
        self.setupConstraints()
        self.setupNavigationButtonActions()
        self.setDelegate()
        self.webView.load(URLRequest(url: self.startURL))
    }
    
    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.setGestureDelegate()
    }

    public override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if isMovingFromParent || isBeingDismissed {
            onClose?()
        }
    }
}

extension SOPTWebView {
    private func initializeViews() {
        self.view.addSubviews(self.navigationBar, self.webView)
    }
    
    private func setupConstraints() {
        self.navigationBar.snp.makeConstraints {
            $0.top.equalTo(self.view.safeAreaLayoutGuide.snp.top)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(Metric.navigationBarHeight)
        }
        
        self.webView.snp.makeConstraints {
            $0.top.equalTo(self.navigationBar.snp.bottom)
            $0.leading.trailing.bottom.equalToSuperview()
        }
    }
    
    private func setupNavigationButtonActions() {
        self.navigationBar
            .signalForClickLeftButton()
            .sink { [weak self] _ in
                guard self?.webView.canGoBack == true else {
                    self?.closeWebView()
                    return
                }
                
                self?.webView.goBack()
            }.store(in: self.cancelbag)
        
        self.navigationBar
            .signalForClickRightButton()
            .sink { [weak self] _ in
                self?.closeWebView()
            }.store(in: self.cancelbag)
    }
    
    private func closeWebView() {
        if let navigationController, navigationController.viewControllers.first !== self {
            navigationController.popViewController(animated: true)
        } else {
            self.dismiss(animated: true)
        }
    }

    private func revealWebView() {
        guard self.webView.alpha == 0 else { return }
        UIView.animate(withDuration: 0.2) {
            self.webView.alpha = 1
        }
    }
    
    private func setDelegate() {
        self.webView.scrollView.delegate = self
        self.webView.navigationDelegate = self
        self.webView.uiDelegate = self
    }
}

extension SOPTWebView: WKNavigationDelegate {
    public func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        guard let url = navigationAction.request.url else {
            decisionHandler(.allow)
            return
        }

        // 커스텀 스킴 처리
        if customSchemeHandler.shouldHandle(url) {
            customSchemeHandler.handle(url)
            decisionHandler(.cancel)
            return
        }

        decisionHandler(.allow)
    }

    public func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        self.revealWebView()
    }

    public func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        self.revealWebView()
    }

    public func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        self.revealWebView()
    }
}

extension SOPTWebView: WKUIDelegate {
    public func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        if navigationAction.targetFrame == nil {
            webView.load(navigationAction.request)
        }
        
        return nil
    }
}

extension SOPTWebView: UIScrollViewDelegate {
    public func scrollViewWillBeginZooming(_ scrollView: UIScrollView, with view: UIView?) {
        scrollView.pinchGestureRecognizer?.isEnabled = false
    }
}

extension SOPTWebView: WKDownloadDelegate {
    
    public func download(_ download: WKDownload, decideDestinationUsing response: URLResponse, suggestedFilename: String) async -> URL? {
        return await downloadManager.download(
            download,
            decideDestinationUsing: response,
            suggestedFilename: suggestedFilename
        )
    }
    
    public func webView(_ webView: WKWebView, navigationAction: WKNavigationAction, didBecome download: WKDownload) {
        download.delegate = self
    }
    
    public func webView(_ webView: WKWebView, navigationResponse: WKNavigationResponse, didBecome download: WKDownload) {
        download.delegate = self
    }
}

// MARK: - UIGestureRecognizerDelegate

extension SOPTWebView: UIGestureRecognizerDelegate {
    private func setGestureDelegate() {
        self.navigationController?.interactivePopGestureRecognizer?.delegate = self
    }
    
    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
}
