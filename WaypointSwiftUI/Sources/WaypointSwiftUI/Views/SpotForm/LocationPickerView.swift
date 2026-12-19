import SwiftUI
import MapKit

/// Lar brukeren slippe en nål hvor som helst på kartet, for steder som ikke dukker opp i søket.
struct LocationPickerView: View {

    let onConfirm: (CLLocationCoordinate2D) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var pickedCoordinate: CLLocationCoordinate2D?
    @State private var cameraPosition: MapCameraPosition

    init(initialCoordinate: CLLocationCoordinate2D?, onConfirm: @escaping (CLLocationCoordinate2D) -> Void) {
        self.onConfirm = onConfirm
        self._pickedCoordinate = State(initialValue: initialCoordinate)

        // Start ved den eksisterende nålen hvis det finnes en, ellers der brukeren er
        if let initialCoordinate {
            self._cameraPosition = State(initialValue: .region(MKCoordinateRegion(center: initialCoordinate,
                                                                                  latitudinalMeters: 1000,
                                                                                  longitudinalMeters: 1000)))
        } else {
            self._cameraPosition = State(initialValue: .userLocation(fallback: .automatic))
        }
    }

    var body: some View {
        NavigationStack {
            // `MapReader` gir oss en proxy som gjør et trykk på skjermen om til en kartkoordinat
            MapReader { mapProxy in
                Map(position: $cameraPosition) {
                    UserAnnotation()

                    if let pickedCoordinate {
                        Marker("New Spot", systemImage: "mappin", coordinate: pickedCoordinate)
                            .tint(Color.waypointOrange)
                    }
                }
                .mapControls {
                    MapUserLocationButton()
                    MapCompass()
                }
                .onTapGesture { tapLocation in
                    didTapMap(at: tapLocation, using: mapProxy)
                }
            }
            .safeAreaInset(edge: .bottom) {
                Text(pickedCoordinate == nil ? "Tap the map to drop a pin" : "Tap somewhere else to move the pin")
                    .font(.subheadline.weight(.semibold))
                    .comicCard()
                    .padding()
            }
            .navigationTitle("Choose Location")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        didTapDone()
                    }
                    .disabled(pickedCoordinate == nil)
                }
            }
        }
    }

    private func didTapMap(at tapLocation: CGPoint, using mapProxy: MapProxy) {
        guard let tappedCoordinate = mapProxy.convert(tapLocation, from: .local) else {
            return
        }

        withAnimation {
            pickedCoordinate = tappedCoordinate
        }
    }

    private func didTapDone() {
        guard let pickedCoordinate else {
            return
        }

        onConfirm(pickedCoordinate)
        dismiss()
    }
}

#Preview {
    LocationPickerView(initialCoordinate: CLLocationCoordinate2D(latitude: 59.9139, longitude: 10.7522)) { _ in
        // no-op
    }
}
