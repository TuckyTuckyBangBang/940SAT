import SwiftUI
import SwiftData

struct AddChildView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query private var appStates: [AppState]

    @State private var name: String = ""
    @State private var birthday: Date = Calendar.current.date(byAdding: .year, value: -4, to: .now) ?? .now

    private var minBirthday: Date {
        Calendar.current.date(from: DateComponents(year: 2006, month: 1, day: 1)) ?? .distantPast
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Child's name", text: $name)
                }
                Section("Birthday") {
                    DatePicker("Birthday", selection: $birthday, in: minBirthday...Date.now, displayedComponents: .date)
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                        .frame(maxWidth: .infinity)
                }
                Section {
                    HStack {
                        Text("Saturdays left")
                        Spacer()
                        Text("\(SaturdayCalculator.saturdaysRemaining(birthday: birthday))")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(BrandColors.indigo)
                    }
                }
            }
            .navigationTitle("Add child")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { add() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func add() {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        let child = Child(name: trimmed, birthday: birthday)
        modelContext.insert(child)
        if appStates.first?.activeChildId == nil {
            appStates.first?.activeChildId = child.id
        }
        try? modelContext.save()
        dismiss()
    }
}
