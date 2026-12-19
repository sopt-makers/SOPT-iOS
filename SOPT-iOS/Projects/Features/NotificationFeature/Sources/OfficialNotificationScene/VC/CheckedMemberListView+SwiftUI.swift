//
//  CheckedMemberListView+SwiftUI.swift
//  NotificationFeature
//
//  Created by 이나연 on 12/18/26.
//  Copyright © 2026 SOPT-iOS. All rights reserved.
//

import SwiftUI

import Domain

import MDS

struct CheckedMemberListView: View {
    @StateObject var viewModel: CheckedMemberListViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            checkedFilters
                .padding(.horizontal, 20)
            
            if !viewModel.isEmpty {
                    MembersList(members: viewModel.displayedMembers)
                        .padding(.top, 16)
            } else {
                Spacer()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .overlay {
            if viewModel.isEmpty {
                emptyMemberList
            }
        }
        .background(MDSSemanticColor.Bg.Layer.basement)
        .task {
            await viewModel.fetchCheckedMembers()
        }
    }
    
    private var checkedFilters: some View {
        HStack(spacing: 10) {
            ForEach(NotificationCheckType.allCases, id: \.self) { filter in
                MDSChipView(
                    title: "\(filter.title) \(viewModel.count(for: filter))명",
                    size: .small,
                    type: .solid,
                    isSelected: viewModel.selectedFilter == filter
                ) {
                    viewModel.selectedFilter = filter
                }
            }
        }
    }
    
    private var emptyMemberList: some View {
        VStack(alignment: .center, spacing: 16) {
            viewModel.selectedFilter.iconImage
                .renderingMode(.template)
                .resizable()
                .foregroundStyle(MDSSemanticColor.Fg.Neutral.ghost)
                .frame(width: 80, height: 80)
            
            Text(viewModel.selectedFilter.emptyMessage)
                .typography(Typography.body1)
                .foregroundStyle(MDSSemanticColor.Fg.Neutral.ghost)
        }
        
    }
}

struct MembersList: View {
    let members: [NoticeCheckMemberModel]
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(members) { member in
                    MemberRow(member: member)
                        .frame(height: 70)
                        .padding(.horizontal, 20)
                    
                    divider
                }
            }
        }
    }
    
    private var divider: some View {
        Rectangle()
            .fill(MDSSemanticColor.Stroke.Neutral.subtle)
            .frame(height: 1)
    }
}

struct MemberRow: View {
    let member: NoticeCheckMemberModel
    
    var body: some View {
        // TODO: mdsavatar 머지되면 추가
        HStack(spacing: 12) {
            Circle()
                .fill(MDSSemanticColor.Bg.Neutral.subtle)
                .frame(width: 50, height: 50)
            
            HStack(spacing: 10) {
                Text(member.name)
                    .typography(Typography.title5)
                    .foregroundColor(MDSSemanticColor.Fg.Neutral.bold)
                Text(member.part)
                    .typography(Typography.label4)
                    .foregroundColor(MDSSemanticColor.Fg.Neutral.subtle)
            }
            
            Spacer()
        }
    }
}
