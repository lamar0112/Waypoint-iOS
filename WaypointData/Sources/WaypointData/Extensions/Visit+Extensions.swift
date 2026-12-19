import WaypointFoundation

/// Hvordan et lagret besøk gjør seg selv om til en domenemodell
extension Visit {
    init(from visitEntity: VisitEntity) {
        self.init(id: visitEntity.id,
                  date: visitEntity.date,
                  note: visitEntity.note,
                  weather: WeatherSnapshot(from: visitEntity),
                  photoData: visitEntity.photoData)
    }
}
