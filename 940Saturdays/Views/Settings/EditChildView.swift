import SwiftUI
import SwiftData

struct EditChildView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query private var allChildren: [Child]
    @Query private var appStates: [AppState]

    let child: Child

    @State private var name: String
    @State private var birthday: Date
    @State private var showDeleteConfirm: Bool = false

    init(child: Child) {
        self.child = child
        _name = State(initialValue: child.name)
        _birthday = State(initialValue: child.birthday)
    }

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

                if allChildren.count > 1 {
                    Section {
                        Button(role: .destructive) {
                            showDeleteConfirm = true
                        } label: {
                            HStack { Image(systemName: "trash"); Text("Delete \(name)") }
                        }
                    } footer: {
                        Text("Also removes all reflections and photos for this child.")
                            .font(.caption)
                    }
                }
            }
            .navigationTitle("Edit child")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .confirmationDialog(
                "Delete \(name)?",
                isPresented: $showDeleteConfirm,
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) { deleteChild() }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private func save() {
        child.name = name.trimmingCharacters(in: .whitespaces)
        child.birthday = birthday
        try? modelContext.save()
        dismiss()
    }

    private func deleteChild() {
        let childId = child.id
        let descriptor = FetchDescriptor<DailyReflection>(
            predicate: #Predicate<DailyReflection> { $0.childId == childId }
        )
        if let reflections = try? modelContext.fetch(descriptor) {
            for r in reflections { modelContext.delete(r) }
        }
        if appStates.first?.activeChildId == child.id {
            appStates.first?.activeChildId = allChildren.first(where: { $0.id != child.id })?.id
        }
        modelContext.delete(child)
        try? modelContext.save()
        dismiss()
    }
}
