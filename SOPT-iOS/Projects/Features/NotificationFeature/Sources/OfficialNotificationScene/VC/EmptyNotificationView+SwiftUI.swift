//
//  EmptyNotificationView+SwiftUI.swift
//  NotificationFeature
//
//  Created by 이나연 on 12/18/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import SwiftUI

import MDS

struct EmptyNotificationView: View {
    var body: some View {
        VStack(alignment: .center) {
            alertView
                .padding(.top, 202)
            
            Spacer()
            
            MDSActionButtonView(
                title: "목록으로 돌아가기",
                variant: .primary,
                size: .large
            ) { }
                .padding(.horizontal, 20)
        }
        .background(Color(SemanticColor.Bg.Layer.basement))
    }
    
    private var alertView: some View {
        VStack(spacing: 26) {
            Image(uiImage: MDSIcon.alertCircleOutlined.image)
                .renderingMode(.template)
                .resizable()
                .frame(width: 100, height: 100)
                .foregroundStyle(MDSSemanticColor.Fg.Neutral.ghost)
            
            VStack(spacing: 8) {
                Text("삭제된 공지예요.")
                    .typography(Typography.title4)
                    .foregroundColor(MDSSemanticColor.Fg.Neutral.ghost)
                
                Text("더 이상 내용을 확인할 수 없어요.")
                    .typography(Typography.label3)
                    .foregroundColor(MDSSemanticColor.Fg.Neutral.ghost)
            }
        }
    }
}

#Preview {
    EmptyNotificationView()
}
