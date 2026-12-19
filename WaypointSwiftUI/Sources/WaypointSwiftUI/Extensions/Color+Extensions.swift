import SwiftUI
import UIKit

/// Tegneseriepaletten. Hver farge har en lys og en mørk variant,
/// så appen ser riktig ut i begge moduser og systemets Liquid Glass-linjer kan tilpasse seg.
extension Color {

    /// Konturer og den «harde» tegneserieskyggen: mørk marineblå i lys modus, myk krem i mørk modus.
    static let ink: Color = Color(light: Color(red: 0.11, green: 0.10, blue: 0.18),
                                  dark: Color(red: 0.95, green: 0.92, blue: 0.86))

    /// Tekst og symboler oppå de sterke fargene. Alltid mørk, så kontrasten holder seg høy i begge moduser.
    static let inkOnColor: Color = Color(red: 0.11, green: 0.10, blue: 0.18)

    /// Den varme papirbakgrunnen bak innholdet.
    static let paper: Color = Color(light: Color(red: 1.0, green: 0.97, blue: 0.90),
                                    dark: Color(red: 0.09, green: 0.09, blue: 0.13))

    /// Overflaten på kort og listerader.
    static let cardSurface: Color = Color(light: .white,
                                          dark: Color(red: 0.16, green: 0.16, blue: 0.22))

    static let waypointOrange: Color = Color(red: 1.0, green: 0.62, blue: 0.24)
    static let waypointYellow: Color = Color(red: 1.0, green: 0.83, blue: 0.23)
    static let waypointGreen: Color = Color(red: 0.40, green: 0.82, blue: 0.48)
    static let waypointBlue: Color = Color(red: 0.36, green: 0.75, blue: 0.98)
    static let waypointPurple: Color = Color(red: 0.72, green: 0.58, blue: 1.0)
    static let waypointPink: Color = Color(red: 1.0, green: 0.52, blue: 0.74)

    /// Fylte vurderingsstjerner. En mørkere gull i lys modus, fordi den sterke oransjen bare nådde 2:1
    /// mot hvitt, og meningsbærende grafikk trenger minst 3:1 (WCAG 2.2, kriterium 1.4.11).
    static let ratingStar: Color = Color(light: Color(red: 0.75, green: 0.45, blue: 0.15),
                                         dark: .waypointOrange)

    /// `nonisolated` så closuren ikke er bundet til hovedaktøren. UIKit kan slå opp farger på hvilken som helst tråd.
    nonisolated init(light: Color, dark: Color) {
        self.init(uiColor: UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }
}
