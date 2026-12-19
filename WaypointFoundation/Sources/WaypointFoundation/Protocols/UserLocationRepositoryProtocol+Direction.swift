import CoreLocation

public extension UserLocationRepositoryProtocol {

    /// Hvilken vei brukeren vender, i grader med klokka fra nord, eller `nil` hvis vi ikke vet.
    ///
    /// Kompasset (`CLHeading`) brukes når det gir en gyldig måling. Uten kompass, for eksempel
    /// i simulatoren, bruker vi retningen brukeren *beveger seg* i (`CLLocation.course`).
    /// Begge deler regnes ut fra data repositoryet allerede har, så ingenting ekstra lagres.
    var facingDirectionInDegrees: Double? {
        // En negativ nøyaktighet betyr at kompassmålingen er ugyldig
        if let currentHeading, currentHeading.headingAccuracy >= 0 {
            // Geografisk nord krever en posisjon. Til vi har en, er magnetisk nord det beste vi kan gjøre.
            return currentHeading.trueHeading >= 0 ? currentHeading.trueHeading : currentHeading.magneticHeading
        }

        // `course` er negativ når brukeren står stille
        if let course = currentLocation?.course, course >= 0 {
            return course
        }

        return nil
    }
}
