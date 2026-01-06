//
//  Measurements+LineGraph.swift
//  RiseAndGrind
//
//  Created by Mitch Baumgartner on 1/6/26.
//

import SwiftUI
import Charts
import Foundation

class MeasurementsLineGraphData: ObservableObject {
    @Published var list: [MeasurementsDataModel] = []
    @Published var xAxisLabel: String = ""
    @Published var dataKey: String = ""
}

struct MeasurementsDataModel: Identifiable, Equatable {
    let id: String
    let bodyWeight: Double?
    let muscleMass: Double?
    let bodyFat: Double?
    let createdAt: Date
}

struct MeasurementsLineGraph: View {
    @ObservedObject var data: MeasurementsLineGraphData
    @State private var scrollPosition: String  = ""
    
    let HEIGHT: CGFloat = 250
    let CHART_SIZE_IN_SEGMENTS: Int = 5
    
    let axisColor: Color = UserDefaults.standard.object(forKey: "appearanceTheme") as? String ?? "Light" == "Light" ? Color(UIColor.chartAxisGray) : Color(UIColor.darkGray)
    let bgColor: Color = Color(Utilities.loadAppearanceTheme(property: "primary"))
    
    static var dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "MM/dd/yy"
        return df
    }()
    
    func formatDate( _ date: Date) -> String {
        let cal = Calendar.current
        let dateComponents = cal.dateComponents([.month, .day, .year], from: date)
        guard let day = dateComponents.day, let month = dateComponents.month, let year = dateComponents.year else {
            return "-"
        }
        let twoDigitYear = year % 100
        return "\(month)/\(day)/\(twoDigitYear)"
    }
    
    func getYValue(dataModel: MeasurementsDataModel) -> Double? {
        if data.dataKey == "Weight" {
            return dataModel.bodyWeight
        } else if data.dataKey == "Muscle" {
            return dataModel.muscleMass
        } else {
            return dataModel.bodyFat
        }
    }
    
    func reverse(data: [MeasurementsDataModel]) -> [MeasurementsDataModel] {
        return data.reversed()
    }
    
    func elementFromEnd(data: [MeasurementsDataModel]) -> MeasurementsDataModel? {
        // Calculate the index of the element CHART_SIZE_IN_SEGMENTS from the end
        let indexFromEnd = data.count - CHART_SIZE_IN_SEGMENTS
        
        if indexFromEnd >= 0 {
            return data[indexFromEnd]
        } else {
            return data.first! // Return the first element if the array has fewer than CHART_SIZE_IN_SEGMENTS elements
        }
    }
    var body: some View {
        VStack {
            let validData = reverse(data: data.list).compactMap { dataModel -> MeasurementsDataModel? in
                guard getYValue(dataModel: dataModel) != nil else { return nil }
                return dataModel
            }
            
            // Calculate min and max Y values
            let yValues = validData.compactMap { getYValue(dataModel: $0) }
            let minY = (yValues.min() ?? 0) - 20
            let maxY = (yValues.max() ?? 100) + 20
            
            Chart(validData) { dataModel in
                if let yValue = getYValue(dataModel: dataModel) {
                    LineMark(
                        x: .value("Month", formatDate(dataModel.createdAt)),
                        y: .value(data.dataKey, yValue)
                    )
                    .interpolationMethod(.linear)
                    .foregroundStyle(Utilities.loadThemeSwiftUI())
                    
                    PointMark(
                        x: .value("Month", formatDate(dataModel.createdAt)),
                        y: .value(data.dataKey, yValue)
                    )
                    .foregroundStyle(.green)
                    .symbolSize(35)
                    .annotation(position: .overlay,
                                alignment: .bottomTrailing,
                                spacing: 8) {
                        Text(String(format: "%.1f", yValue))
                            .font(.system(size: 10))
                            .foregroundColor(Color(UIColor.lightGray))
                    }
                }
            }
            .chartYScale(domain: minY...maxY)
            .background(bgColor)
            .chartYAxis {
                AxisMarks(position: .trailing, values: .stride(by: 10)) { value in
                    AxisTick().foregroundStyle(axisColor)
                    AxisGridLine().foregroundStyle(axisColor)
                    AxisValueLabel()
                        .foregroundStyle(Color(UIColor.lightGray))
                }
            }
            .chartScrollableAxes(.horizontal)
            .chartXVisibleDomain(length: CHART_SIZE_IN_SEGMENTS)
            .chartXAxis {
                AxisMarks() { value in
                    AxisTick().foregroundStyle(axisColor)
                    AxisGridLine().foregroundStyle(axisColor)
                    AxisValueLabel()
                        .foregroundStyle(Color(UIColor.lightGray))
                }
            }
            .onChange(of: data.list) { view in
                DispatchQueue.main.async {
                    if let graphStartDate = elementFromEnd(data: reverse(data: data.list))?.createdAt {
                        scrollPosition = formatDate(graphStartDate)
                    }
                }
            }
            .if(!scrollPosition.isEmpty) { view in
                view.chartScrollPosition(initialX: scrollPosition)
            }
        }
        .background(bgColor)
        .frame(height: HEIGHT)
    }

    
}
