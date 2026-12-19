import SwiftUI

import WaypointFoundation
import WaypointMocks

/// Viser postkortet fra en innsjekking og lar brukeren dele det som et bilde.
///
/// Det er her «posting» skjer, uten server og uten konto: delearket sender bildet videre
/// til Meldinger, Instagram eller hva brukeren vil. Brukeren ser hele kortet før det deles.
struct PostcardSheet: View {

    let spot: Spot
    let visit: Visit

    @Environment(\.dismiss) private var dismiss
    @Environment(\.displayScale) private var displayScale
    @State private var postcardImage: UIImage?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if let postcardImage {
                        // Vi viser selve bildet som deles, ikke visningen, så det brukeren ser er det andre får
                        Image(uiImage: postcardImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 420)
                            .accessibilityLabel("Postcard from \(spot.name)")

                        makeShareButton(for: postcardImage)
                            .frame(maxWidth: 420)
                    } else {
                        ProgressView("Making your postcard…")
                            .padding(.vertical, 60)
                    }

                    Text("The postcard is shared as an image. Send it in Messages, post it on Instagram or save it to Photos.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
                .frame(maxWidth: .infinity)
            }
            .background(Color.paper)
            .navigationTitle("Postcard")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .task {
                renderPostcard()
            }
        }
    }

    private func makeShareButton(for image: UIImage) -> some View {
        let sharedImage = Image(uiImage: image)

        return ShareLink(item: sharedImage,
                         message: Text("\(spot.name), found with Waypoint"),
                         preview: SharePreview("Postcard from \(spot.name)", image: sharedImage)) {
            Label("Share Postcard", systemImage: "square.and.arrow.up")
        }
        .buttonStyle(.comic())
    }

    /// Utenfor forelesningene: `ImageRenderer` tegner en SwiftUI-visning som et bilde.
    /// Vi tegner i skjermens oppløsning (`displayScale`), så bildet blir skarpt, og alltid i lys modus,
    /// fordi et postkort skal se likt ut for den som får det.
    private func renderPostcard() {
        let renderer = ImageRenderer(content: PostcardView(spot: spot, visit: visit)
            .environment(\.colorScheme, .light))
        renderer.scale = displayScale
        postcardImage = renderer.uiImage
    }
}

#Preview {
    PostcardSheet(spot: MockData.spots[0], visit: MockData.spots[0].visits.first ?? Visit())
}
