//
//  OfficialNotificationDetailView.swift
//  NotificationFeature
//
//  Created by 이나연 on 11/18/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import SwiftUI
import UIKit

import Domain

import Kingfisher
import MDS

struct OfficialNotificationDetailView: View {
    @StateObject var viewModel: OfficialNotificationDetailViewModel

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                if let detail = viewModel.noticeDetail {
                    VStack(alignment: .leading, spacing: 16) {
                        textSection(detail)
                        ImagesListView(
                            imageUrls: detail.imageUrls,
                            onZoomTap: { viewModel.onZoomInButtonTap?($0) }
                        )
                        if !detail.link.isEmpty {
                            openLinkButton
                        }
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(MDSSemanticColor.Bg.Neutral.ghost, in: RoundedRectangle(cornerRadius: 10))
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
            .frame(maxWidth: .infinity)
            .refreshable { await viewModel.fetchNotificationDetail() }
    
            FooterView(
                isChecked: viewModel.isChecked,
                isLoaded: viewModel.noticeDetail != nil,
                onMemberListTap: { viewModel.onCheckedMemberListTap?() },
                onCheckTap: { Task { await viewModel.checkButtonTapped() } }
            )
        }
        .background(MDSSemanticColor.Bg.Layer.basement)
        .task {
            await viewModel.fetchNotificationDetail()
        }
    }
}

extension OfficialNotificationDetailView {
    private func textSection(_ detail: OfficialNoticeDetailModel) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            header(detail)
            content(detail.content)
        }
    }

    private func header(_ detail: OfficialNoticeDetailModel) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(detail.title)
                    .foregroundColor(MDSSemanticColor.Fg.Neutral.bold)
                    .typography(Typography.title4)

                Text(viewModel.createdDateText)
                    .foregroundColor(MDSSemanticColor.Fg.Neutral.subtle)
                    .typography(Typography.label4)
            }
            divider
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(MDSSemanticColor.Stroke.Neutral.default)
            .frame(height: 1)
    }

    private func content(_ text: String) -> some View {
        Text(text)
            .foregroundColor(MDSSemanticColor.Fg.Neutral.bold)
            .typography(Typography.body1)
    }
    
    private var openLinkButton: some View {
        Button(action: {
            viewModel.linkButtonTapped()
        }) {
            HStack(spacing: 4) {
                Image(uiImage: MDSIcon.arrowUpRightOutlined.image)
                    .resizable()
                    .frame(width: 16, height: 16)
                Text(viewModel.linkTitle)
                    .typography(Typography.label3)
                    .tint(MDSSemanticColor.Fg.Neutral.bold)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
        }
        .background(MDSSemanticColor.Bg.Neutral.subtle, in: RoundedRectangle(cornerRadius: 8))
    }
}

struct ImagesListView: View {
    let imageUrls: [String]
    let onZoomTap: ((String) -> Void)?

    var body: some View {
        VStack(alignment: .center, spacing: 16) {
            ForEach(imageUrls, id: \.self) { url in
                notificationImage(url: url)
            }
        }
    }

    private func notificationImage(url: String) -> some View {
        Rectangle()
            .fill(MDSSemanticColor.Bg.Neutral.subtle)
            .aspectRatio(3 / 2, contentMode: .fill)
            .frame(maxWidth: .infinity)
            .overlay {
                KFImage(URL(string: url))
                    .resizable()
                    .scaledToFill()
                    .allowsHitTesting(false)
            }
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(alignment: .bottomTrailing) {
                Button { onZoomTap?(url) } label: { zoomIcon }
                    .padding([.trailing, .bottom], 16)
            }
    }

    private var zoomIcon: some View {
        ZStack {
            Circle()
                .fill(MDSSemanticColor.Bg.Layer.basement.opacity(0.3))

            Image(uiImage: MDSIcon.zoomInOutlined.image)
                .renderingMode(.template)
                .resizable()
                .foregroundColor(MDSSemanticColor.Fg.Neutral.bold)
                .frame(width: 20, height: 20)
        }
        .frame(width: 32, height: 32)
    }
}

struct FooterView: View {
    let isChecked: Bool
    let isLoaded: Bool
    let onMemberListTap: () -> Void
    let onCheckTap: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                checkedMemberCountText
                Spacer()
                checkMemberButton
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            
            MDSActionButtonView(
                title: isChecked ? "확인 완료" : "공지 확인하기",
                variant: .primary,
                size: .large
            ) {
                onCheckTap()
            }
            .disabled(isChecked || !isLoaded)
            .padding(.horizontal, 20)
            
            Text("버튼을 누르면 확인한 멤버로 표시됩니다.")
                .typography(Typography.body2)
                .foregroundStyle(MDSSemanticColor.Fg.Neutral.subtle)
                .frame(height: 22)
                .padding(.top, 8)
               
        }
        .frame(maxWidth: .infinity)
        .frame(height: 136)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(MDSSemanticColor.Stroke.Neutral.subtle)
                .frame(height: 1)
        }
    }
    
    private var checkedMemberCountText: some View {
        let count = Text("4명") // TODO: 서버 API 개발 후 수정
            .foregroundColor(MDSSemanticColor.Fg.Information.default)

        return Text("\(count)이 확인했어요")
            .foregroundColor(MDSSemanticColor.Fg.Neutral.bold)
            .typography(Typography.label3)
    }
    
    private var checkMemberButton: some View {
        Button(action: onMemberListTap) {
            HStack(spacing: 2) {
                Text("확인한 멤버 보기")
                    .typography(Typography.label3)
                    .foregroundStyle(MDSSemanticColor.Fg.Neutral.subtle)
                
                Image(uiImage: MDSIcon.chevronRightOutlined.image)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 16, height: 16)
                    .foregroundStyle(MDSSemanticColor.Fg.Neutral.subtle)
            }
        }
    }
}
