//
//  HomeView.swift
//  wooryMeal
//
//  Created by Hyun on 9/24/26.
//

import SwiftUI

struct HomeView: View {
    @Environment(\.scenePhase) var scenePhase
    @ObservedObject private var menuVM = MenuViewModel()
    /// View propertires
    @State private var currentWeek: [Date.Day] = Date.currentWeek
    @State private var selectedDate: Date?
    @State private var today: Date?
    
    @State private var scrollPositionID: Date.Day.ID?
    @State private var isSettingPresented = false
    
    let meal = Meal(rice: ["쌀밥","현미밥"], soup: "곤약어묵탕", dishes: ["국물떡볶이", "모둠튀김", "봄동겉절이"], kimchi: "깍두기", plusCorner: ["그린샐러드","매실주스"])

    /// For Matched Geometry Effect
    @Namespace private var namespace
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { scrollProxy in
                HeaderView(
                    onDateTap: { date in
                        guard let day = currentWeek.first(where: {
                            $0.date.isSame(date)
                        }) else {
                            return
                        }
                        
                        withAnimation(.snappy(duration: 0.25, extraBounce: 0)) {
                            scrollProxy.scrollTo(day.id, anchor: .top)
                        }
                        
                        selectedDate = date
                    },
                    onSettingTap: {
                        isSettingPresented = true
                    }
                )
                .sheet(isPresented: $isSettingPresented) {
                    
                }
                .environment(\.colorScheme, .dark)
                
                GeometryReader {
                    let size = $0.size
                    
                    ScrollView(.vertical) {
                        LazyVStack(spacing: 15, pinnedViews: [.sectionHeaders]) {
                            ForEach(currentWeek) { day in
                                let date = day.date
                                let isLast = currentWeek.last?.id == day.id
                                
                                Section {
                                    VStack(alignment: .leading, spacing: 15){
                                        let dateString = date.string("yyyy-MM-dd")
                                        let menu = menuVM.todayMenu?.date == dateString
                                            ? menuVM.todayMenu
                                            : menuVM.menus.first(where: { $0.date == dateString })
                                        
                                        if menu == nil {
                                            TaskRow(isEmpty: true, meal: mealListView(meal: Meal()))
                                        } else {
                                            if menuVM.region == RegionType.pyeongtaek {
                                                TaskRow(label: "아침", meal: mealListView(meal: menu?.meals.breakfast ?? Meal()))
                                            }
                                            TaskRow(label: "점심", order: menu?.order, meal: mealListView(meal: menu?.meals.lunch ?? Meal()))
                                            TaskRow(label: "저녁", meal: mealListView(meal: menu?.meals.dinner ?? Meal()))
                                            //MenuView(mealData: menu?.meals.lunch, type: "점심", preferredMenu: [])
                                            //MenuView(mealData: menu?.meals.dinner, type: "저녁", preferredMenu: [])
                                        }
                                    }
                                    .frame(maxWidth:.infinity)
                                    .padding(.leading, 70)
                                    .padding(.top, -70)
                                    .padding(.bottom, 10)
                                    .frame(minHeight: isLast ? size.height - 110 : nil, alignment: .top)
                                } header: {
                                    VStack(spacing: 4) {
                                        Text(date.string("EEE"))
                                        
                                        Text(date.string("dd"))
                                            .font(.largeTitle.bold())
                                    }
                                    .frame(width: 55, height: 70)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                .id(day.id)
                            }
                        }
                        .scrollTargetLayout()
                    }
                    .contentMargins(.all, 20, for: .scrollContent)
                    .contentMargins(.vertical, 20, for: .scrollIndicators)
                    .scrollPosition(id: $scrollPositionID, anchor: .top)
                    .onChange(of: scrollPositionID) { _, newID in
                        selectedDate = currentWeek.first(where: { $0.id == newID })?.date
                    }
                    .safeAreaPadding(.bottom, 70)
                    .padding(.bottom, -70)
                }
                .background(.background)
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 30, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 30, style: .continuous))
                .environment(\.colorScheme, .light)
                .ignoresSafeArea(.all, edges: .bottom)

            }
        }
        .background(.mainBackground)
        .onAppear() {
            guard selectedDate == nil else { return }
            today = currentWeek.first(where: {$0.date.isSame(.now)})?.date
            selectedDate = today
            
            //menuVM.fetchMenus()
            if let firstDate = currentWeek.first?.date {
                menuVM.fetchMenus(from: firstDate.string("yyyy-MM-dd"))
            }
            print(scenePhase, "<- onAppear")
        }
        .onChange(of: scenePhase) {
            print(scenePhase)
            if scenePhase == .inactive {
                //menuVM.fetchMenus()
                if let firstDate = currentWeek.first?.date {
                    menuVM.fetchMenus(from: firstDate.string("yyyy-MM-dd"))
                }
            }
        }
    }

    /// HeaderView
    @ViewBuilder
    func HeaderView(
        onDateTap: @escaping (Date) -> Void,
        onSettingTap: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack{
                Image(.wooryLogo)
                    .resizable()
                    .scaledToFit()
                    .frame(width:100)
                
                Spacer(minLength: 0)
                Picker("조회 지역", selection: $menuVM.region){
                    Text("용인 연구소").tag(RegionType.yongin)
                    Text("평택 공장").tag(RegionType.pyeongtaek)
                }

                Button(action: onSettingTap) {
                    Image(systemName: "gearshape")
                        .font(.title3)
                        .foregroundStyle(.white)
                }
            }
            
            /// Week View
            HStack(spacing: 0) {
                ForEach(currentWeek) { day in
                    let date = day.date
                    let isSameDate = date.isSame(selectedDate)
                    let isToday = date.isSame(today)
                    
                    VStack(spacing: 6) {
                        Text(date.string("EEE"))
                            .font(.caption)
                        
                        Text(date.string("dd"))
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundStyle(isSameDate ? .black:.white)
                            .frame(width: 38, height: 38)
                            .background {
                                if isToday {
                                    Circle()
                                        .fill(.red)
                                }
                                if isSameDate {
                                    Circle()
                                        .fill(.white)
                                        .matchedGeometryEffect(id: "ACTIVEDATE", in: namespace)
                                }
                            }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(.rect)
                    .onTapGesture {
                        onDateTap(date)
                    }
                }
            }
            .animation(.snappy(duration: 0.25, extraBounce: 0), value: selectedDate)
            .frame(height: 80)
            .padding(.vertical, 5)
            .offset(y:5)
            
            HStack {
                Text(selectedDate?.string("MMM") ?? "")
                
                Spacer()
                
                Text(selectedDate?.string("YYYY") ?? "")
            }
            .font(.caption2)
        }
        .padding([.horizontal, .top], 15)
        .padding(.bottom, 10)
    }
}

struct TaskRow: View {
    var isEmpty: Bool = false
    var label: String = ""
    var order: [String]? = nil
    let meal: mealListView
    
    var body: some View{
        Group{
            if isEmpty{
                VStack(spacing: 8) {
                    Text("미운영")
                        .fontWeight(.medium)
                    
                    /*
                    Text("Try Adding some New Meals")
                        .font(.caption2)
                        .foregroundStyle(.gray)
                     */
                }
                .frame(height: 100)
                .frame(maxWidth: .infinity)
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        /*
                        Circle()
                            .fill(label == "아침" ? .green:
                                    label == "점심" ? .red:.blue)
                            .frame(width: 8, height: 5)
                         */
                        Text(label)
                            .font(.system(size: 15))
                            .fontWeight(.semibold)

                        Spacer(minLength: 0)
                        
                        if let orderText = order?.joined(separator: " → ") {
                            Text(orderText)
                                .font(.caption)
                                .foregroundStyle(.gray)
                        }
                    }
                    .padding(.bottom, 5)

                    meal
                        .font(.system(size: 14))
                        .fontWeight(.medium)
                    
                }
                .padding(15)
            }
        }
        .background {
            RoundedRectangle(cornerRadius: 15)
                .fill(.background)
                .shadow(color: .black.opacity(0.35), radius: 1)
        }
    }
}

#Preview {
    HomeView()
}
