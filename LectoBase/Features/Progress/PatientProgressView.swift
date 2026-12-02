import SwiftUI
import Charts

/// Admin: a patient's accuracy over time, one section per skill.
struct PatientProgressView: View {
    let patient: Patient

    var body: some View {
        List {
            ForEach(Skill.allCases) { skill in
                Section {
                    SkillProgressSection(skill: skill, sessions: patient.sessions)
                } header: {
                    Text(skill.title).font(.title2.bold()).foregroundStyle(.primary).textCase(nil)
                }
            }
        }
        .navigationTitle(patient.fullName)
    }
}

private struct SkillProgressSection: View {
    let skill: Skill
    let sessions: [ExerciseSession]

    private static let correctas = "Correctas"
    private static let sinPista = "Correctas sin pista"

    var body: some View {
        let points = ProgressSeries.points(for: skill, sessions: sessions)
        if points.isEmpty {
            Text("Sin datos todavía")
                .foregroundStyle(.secondary)
                .padding(.vertical, 8)
        } else {
            chart(points)
                .frame(height: 280)
                .padding(.vertical, 12)
            ForEach(points.reversed()) { point in
                if let s = sessions.first(where: { $0.id == point.id }) {
                    HStack {
                        Text(s.date, format: .dateTime.day().month(.abbreviated).year().hour().minute())
                        Spacer()
                        Text("\(s.correct) de \(s.total) correctas · \(s.correctWithoutHint) sin pista" + Self.detail(s))
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    /// " · nivel N" and " · con puntuación" for sentence sessions.
    private static func detail(_ s: ExerciseSession) -> String {
        guard let level = s.level else { return "" }
        return " · nivel \(level)" + (s.punctuation == true ? " · con puntuación" : "")
    }

    private func chart(_ points: [ProgressPoint]) -> some View {
        Chart {
            ForEach(ProgressSeries.levelMarks(for: skill, sessions: sessions), id: \.date) { mark in
                RuleMark(x: .value("Fecha", mark.date))
                    .foregroundStyle(Color.gray)
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                    .accessibilityLabel("Nivel \(mark.level)")
                    .annotation(position: .top, alignment: .leading) {
                        Text("Nivel \(mark.level)")
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                    }
            }
            ForEach(points) { p in
                LineMark(x: .value("Fecha", p.date), y: .value("%", p.percentCorrect))
                    .foregroundStyle(by: .value("Serie", Self.correctas))
                PointMark(x: .value("Fecha", p.date), y: .value("%", p.percentCorrect))
                    .foregroundStyle(by: .value("Serie", Self.correctas))
                LineMark(x: .value("Fecha", p.date), y: .value("%", p.percentCorrectWithoutHint))
                    .foregroundStyle(by: .value("Serie", Self.sinPista))
                PointMark(x: .value("Fecha", p.date), y: .value("%", p.percentCorrectWithoutHint))
                    .foregroundStyle(by: .value("Serie", Self.sinPista))
            }
        }
        .chartForegroundStyleScale([Self.correctas: Color.blue, Self.sinPista: Color.orange])
        .chartYScale(domain: 0...100)
        .chartYAxis {
            AxisMarks(values: [0, 25, 50, 75, 100]) { value in
                AxisGridLine()
                AxisValueLabel { Text("\(value.as(Int.self) ?? 0) %") }
            }
        }
        .chartLegend(position: .top, alignment: .leading)
    }
}
