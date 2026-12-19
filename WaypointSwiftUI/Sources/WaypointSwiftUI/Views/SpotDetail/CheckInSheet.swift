import SwiftUI
import PhotosUI

import WaypointFoundation
import WaypointMocks

/// Lar brukeren legge til et valgfritt notat og bilde før innsjekking.
///
/// Bildet er det nærmeste vi kommer å «fange» et sted: bevis på øyeblikket du var der.
/// Vi bruker bildevelgeren i stedet for kameraet, fordi iOS-simulatoren ikke har kamera.
struct CheckInSheet: View {

    let spot: Spot
    /// Gir en feilmelding hvis besøket ikke ble lagret, så arket kan beholde utkastet.
    let onConfirm: (_ note: String, _ photoData: Data?) -> String?

    @Environment(\.dismiss) private var dismiss
    @State private var note: String = ""
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var loadedPhotoItem: PhotosPickerItem?
    @State private var isSubmitting: Bool = false
    @State private var checkInErrorMessage: String?
    @State private var photoErrorMessage: String?

    private var isLoadingPhoto: Bool {
        selectedPhotoItem != loadedPhotoItem
    }

    var body: some View {
        NavigationStack {
            Form {
                if let checkInErrorMessage {
                    Section {
                        Label(checkInErrorMessage, systemImage: "exclamationmark.circle")
                            .foregroundStyle(.red)
                    }
                }

                Section {
                    TextField("How was it? (optional)", text: $note, axis: .vertical)
                        .lineLimit(3...6)
                } header: {
                    Text(spot.name)
                } footer: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("You'll earn \(ExplorerProgress.xpForNextCheckIn(at: spot)) XP for this check-in.")
                        Text("Check-ins work offline. Weather is saved if a recent forecast is already available.")
                    }
                }

                makePhotoSection()
            }
            .scrollContentBackground(.hidden)
            .background(Color.paper)
            .navigationTitle("Check In")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .disabled(isSubmitting)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Check In") {
                        didTapCheckIn()
                    }
                    // Vent på bildet, så det ikke forsvinner fordi man sjekker inn et øyeblikk for tidlig
                    .disabled(isLoadingPhoto || isSubmitting)
                }
            }
            .task(id: selectedPhotoItem) {
                await didPickPhoto(selectedPhotoItem)
            }
        }
        .presentationDetents([.medium, .large])
        .interactiveDismissDisabled(isSubmitting)
    }

    private func makePhotoSection() -> some View {
        Section {
            if let photoData, let photo = UIImage(data: photoData) {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 160)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .listRowInsets(EdgeInsets())
                    .accessibilityLabel("Photo for this check-in")
            }

            // Regnes ut før label-closuren, fordi PhotosPicker kan bygge etiketten sin utenfor hovedaktøren
            let photoButtonTitle: String = photoData == nil ? "Add a Photo" : "Change Photo"
            let isShowingSpinner: Bool = isLoadingPhoto

            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                HStack {
                    Label(photoButtonTitle, systemImage: "photo")
                    if isShowingSpinner {
                        Spacer()
                        ProgressView()
                    }
                }
            }

            if photoData != nil {
                Button(role: .destructive) {
                    photoData = nil
                    selectedPhotoItem = nil
                    loadedPhotoItem = nil
                    photoErrorMessage = nil
                } label: {
                    Label("Remove Photo", systemImage: "trash")
                }
            }
        } header: {
            Text("Photo")
        } footer: {
            Text(photoErrorMessage ?? "Your check-in photos become a photo diary of the places you've been.")
        }
    }

    private func didPickPhoto(_ photoItem: PhotosPickerItem?) async {
        guard let photoItem, photoItem != loadedPhotoItem else {
            return
        }

        photoErrorMessage = nil
        let newPhotoData = try? await PhotoProcessing.loadCompressedJPEGData(from: photoItem)
        // En tidligere bildejobb kan bli ferdig etter at brukeren har valgt et nytt bilde.
        guard !Task.isCancelled, selectedPhotoItem == photoItem else {
            return
        }

        if let newPhotoData {
            photoData = newPhotoData
        } else {
            photoErrorMessage = "That photo couldn't be loaded. Try another one."
        }
        loadedPhotoItem = photoItem
    }

    private func didTapCheckIn() {
        guard !isLoadingPhoto, !isSubmitting else {
            return
        }

        isSubmitting = true
        checkInErrorMessage = onConfirm(note, photoData)
        if checkInErrorMessage == nil {
            dismiss()
        } else {
            isSubmitting = false
        }
    }
}

#Preview {
    CheckInSheet(spot: MockData.spots[0]) { _, _ in nil }
}
