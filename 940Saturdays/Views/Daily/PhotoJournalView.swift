import SwiftUI
import PhotosUI

struct PhotoJournalView: View {
    let memory: String
    @Binding var photoData: Data?

    let onSave: () -> Void
    let onSkip: () -> Void

    @State private var pickerItem: PhotosPickerItem?

    private var image: UIImage? {
        guard let data = photoData else { return nil }
        return UIImage(data: data)
    }

    var body: some View {
        ZStack {
            BrandColors.darkBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    header
                    picker
                    if let image {
                        preview(image: image)
                    }
                    Spacer(minLength: 12)
                    ctaRow
                }
                .padding(24)
            }
        }
        .onChange(of: pickerItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    await MainActor.run { photoData = data }
                }
            }
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            Image(systemName: "camera.fill")
                .font(.system(size: 24))
                .foregroundStyle(BrandColors.lightPurple)
            Text("Add a photo from today")
                .font(BrandTypography.headline(22, weight: .bold))
                .tracking(-0.4)
                .foregroundStyle(.white)
            Text("It becomes part of your time capsule.")
                .font(BrandTypography.body(13))
                .foregroundStyle(.white.opacity(0.45))
        }
        .padding(.top, 12)
    }

    private var picker: some View {
        PhotosPicker(selection: $pickerItem, matching: .images, photoLibrary: .shared()) {
            VStack(spacing: 10) {
                Image(systemName: photoData == nil ? "photo.on.rectangle.angled" : "checkmark.circle.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(photoData == nil ? BrandColors.lightPurple : BrandColors.emerald)
                Text(photoData == nil ? "Choose from camera roll" : "Photo selected — tap to change")
                    .font(BrandTypography.body(13, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.75))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 28)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                            .foregroundStyle(Color.white.opacity(0.15))
                    )
            )
        }
    }

    private func preview(image: UIImage) -> some View {
        HStack(spacing: 12) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text("CAPTION")
                    .sectionLabel()
                    .foregroundStyle(.white.opacity(0.4))
                Text(memory.isEmpty ? "No caption yet" : memory)
                    .font(BrandTypography.body(13))
                    .foregroundStyle(.white.opacity(0.8))
                    .lineLimit(3)
            }
            Spacer()
        }
        .padding(12)
        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var ctaRow: some View {
        VStack(spacing: 12) {
            Button {
                HapticFeedback.light()
                onSave()
            } label: {
                Text("Save to time capsule ♥")
                    .font(BrandTypography.body(16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(BrandGradients.primary, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .opacity(photoData == nil ? 0.5 : 1)
            }
            .disabled(photoData == nil)

            Button(action: onSkip) {
                Text("Skip for tonight")
                    .font(BrandTypography.body(13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.5))
            }
        }
    }
}
