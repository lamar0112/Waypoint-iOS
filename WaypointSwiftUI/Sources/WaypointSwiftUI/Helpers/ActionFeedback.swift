import UIKit

/// En kort vibrasjon etter de viktige handlingene, så brukeren kjenner at lagring eller sletting virket.
///
/// Innsjekkingen bruker SwiftUI sin `.sensoryFeedback`, fordi den visningen blir værende på skjermen.
/// Lagring og sletting lukker skjermen med en gang, og en `.sensoryFeedback` på en visning
/// som er i ferd med å forsvinne, spilles kanskje aldri. Derfor ber vi UIKit spille den med en gang i stedet.
enum ActionFeedback {

    static func didSaveSpot() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func didDeleteSpot() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }
}
