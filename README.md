# Waypoint

Individuelt eksamensprosjekt i iOS-programmering (PG5602) ved Høyskolen Kristiania.

Waypoint er en reisejournal for steder du selv har lyst til å besøke eller huske. Du kan lagre et utsiktspunkt, en kafé eller et veggmaleri, få forslag til en kort tur fra kartet og sjekke inn når du kommer fram. Journal samler besøkene, og du kan dele et besøk som postkort.

## Kjøre appen

1. Åpne `Waypoint.xcodeproj` i Xcode 27.2.
2. Velg skjemaet **Waypoint** og en simulator med iOS 27, for eksempel iPhone 18 Pro.
3. Trykk ⌘R. Gi tilgang til presis posisjon for å prøve innsjekking. Appen bruker internett for stedsøk, avganger og vær.

I simulatoren kan du sette posisjonen med **Features → Location → Custom Location**. Bruk koordinatene på detaljsiden til et lagret sted og vent på en oppdatert posisjon før du prøver Check In. Velg **City Run** for å se hvordan kartets retningskjegle reagerer på simulert bevegelse.

## Funksjonalitet

- **Explore** viser egne steder på et MapKit-kart. Radaren peker mot nærmeste ubesøkte sted. Nearby Walk foreslår opptil tre av de ubesøkte stedene du allerede har lagret. Det nummererte oversiktskartet viser stoppene, og avstandene i lista er oppgitt i luftlinje. Detaljsiden åpnet fra turforslaget kan gi gangveibeskrivelse i Apple Maps.
- **My Spots** samler de lagrede stedene. Velg posisjon via Entur-søk, kart eller nåværende posisjon. Detaljsiden viser eventuell stedsinformasjon, vær og avganger i nærheten. Veibeskrivelsen åpnes i Apple Maps.
- **Journal** viser daterte innsjekkinger med de nyeste først. Et besøk kan ha notat, bilde og vær. Fra besøket kan du åpne stedet eller lage et postkortbilde som kan deles via iOS.
- **Progress** viser XP, nivå og klistremerker som regnes ut fra lagrede steder og besøk.

## Teknisk oversikt

| Område | I Waypoint |
|---|---|
| Swift og SwiftUI | Appen er skrevet i Swift med SwiftUI som grensesnitt. Den bruker lokale Swift-pakker og Apple-rammeverk. |
| Egne geografiske objekter | Brukeren velger koordinater og lagrer et sted med navn og kategori. Et sted kan også inneholde tips, vurdering, prisnivå, adresse og bilde. |
| Lokal lagring og CRUD | `SpotRepository` oppretter, leser, redigerer og sletter steder i SwiftData. Innsjekkinger lagres som besøk knyttet til stedet. |
| Eksterne API-er | Entur Geocoder finner steder og holdeplasser. Journey Planner henter avganger, og MET Locationforecast gir værvarsel for stedets koordinater (Entur AS, u.å., 2026; Meteorologisk institutt, u.å.). |
| Core Location | Posisjon brukes til avstand, radar, turforslag og innsjekking. Den kan også brukes som koordinat for et nytt sted. |
| Flere Apple-rammeverk | MapKit viser steder og lar brukeren velge et punkt på kartet. PhotosUI lar brukeren velge bilder til sted eller besøk. |
| iOS-konvensjoner | Appen bruker systemets faner, navigasjon, verktøylinje, ark og deling. Sletting ber om bekreftelse før stedet og tilhørende besøk fjernes. |

## Arkitektur

`MyApp` oppretter SwiftData-containeren og kobler de konkrete repositoriene til tjenestene. Med `@Entry` og `@Environment` får visningene tilgang til repositoriene gjennom protokoller. Forhåndsvisninger kan sette inn mocks med de samme protokollene (Arnesen, 2026a, øving 7–8 og 11–14).

| Pakke | Ansvar |
|---|---|
| `WaypointFoundation` | Domenemodeller, protokoller, regler for innsjekking og fremdrift. |
| `WaypointData` | SwiftData-skjema, migrering, CRUD og repositorier for stedsøk, vær og avganger. |
| `WaypointNetworking` | HTTP-forespørsler og dekoding av Entur- og MET-svar. |
| `WaypointLocation` | Core Location, tillatelser, posisjonsmålinger og kompassretning. |
| `WaypointSwiftUI` | Skjermer, skjemaer, kart, postkort og visuell stil. |
| `WaypointMocks` | Testdata og erstatninger for tjenester og repositorier. |

SwiftData har to modeller. Ett `SpotEntity` kan ha flere `VisitEntity`, og relasjonen sletter besøkene når stedet slettes. V2 innførte valgfrie værfelter på besøk. V3 innførte et valgfritt besøksbilde. `WaypointMigrationPlan` fører lagrede data gjennom de to lettvektsstegene, slik at også besøk med det første skjemaet kan vises i Journal (Arnesen, 2026a, øving 10).

## Designvalg og brukervennlighet

Den visuelle stilen tar utgangspunkt i et tegnet reisepass. Kartnåler, kort og klistremerker gir farge til kartet og passet. Fanene og navigasjonen følger systemets egen oppførsel. På kartet går det an å panorere og zoome med vanlige bevegelser. Markørene endrer detaljnivå når kartutsnittet blir større eller mindre (Apple Inc., 2024; Arnesen, 2026a, øving 16–18).

Routes i Pokémon GO lar spillere lage og følge turer som går forbi steder i nærmiljøet (The Pokémon GO team, 2023). Waypoint bruker også kartet som utgangspunkt for å gå ut, med steder fra brukerens egen samling og en journal over besøkene. Oleksy og Wnuk (2017) fant en sammenheng mellom tilfredshet med spillet og sterkere tilknytning til stedene der deltakerne spilte. I Waypoint knytter innsjekking, notater og postkort fremdriften til det konkrete besøket.

Detaljsiden gir vær og avganger hver sin lastetilstand. Et problem med én forespørsel gir en feilmelding der informasjonen skulle ha stått, og resten av siden kan fortsatt brukes. Bekreftelsen ved sletting forklarer hva som fjernes. `AdaptiveStack` stabler innhold ved store tekststørrelser. Meningsbærende symboler får tekstetiketter, og feiringen tar hensyn til Reduce Motion (Apple Inc., 2025; Arnesen, 2026b).

Apple anbefaler å forklare hvorfor en app trenger tilgang til personopplysninger (Apple Inc., 2023). Waypoint ber om posisjon mens appen er i bruk. Posisjonen brukes blant annet til å vise avstand og avgjøre innsjekking. Entur får søketeksten og kan få avrundede koordinater for å rangere treff i nærheten. Vær og avgangsoppslag bruker koordinatene til det lagrede stedet. Steder, besøk og valgte bilder lagres på enheten. Postkortets forhåndsvisning viser hva som følger med når brukeren velger å dele, blant annet eventuelt notat, bilde, dato og sted.

## Emner brukt i prosjektet

| Pensum (Arnesen, 2026a) | Eksempel i prosjektet |
|---|---|
| Øving 3–4 om faner, lister og navigasjon | `RootView`, `SpotListView` og detaljsiden. |
| Øving 5 om `Decodable`, `async` og `throws` | Entur- og MET-responsene, klienten og lastetilstandene. |
| Øving 7–8 om repository, service og feil | `PlaceSearchRepository`, `TransitRepository` og nettverkstjenestene. |
| Øving 9–10 om SwiftData og migrering | Steder, besøk og `WaypointMigrationPlan`. |
| Øving 11–14 om lokale pakker, `@Entry` og mocks | `MyApp`, `RepositoryKeys` og `WaypointMocks`. |
| Øving 16–20 om kart, geografiske data og Core Location | `ExploreMapView`, `UserLocationRepository` og retningskjeglen i `UserLocationMarker`. |

## Tekniske valg

- `CheckInRule` krever presis posisjon, en måling på høyst 60 sekunder med høyst 50 meters horisontal usikkerhet og høyst 150 meters målt avstand til stedet. `SpotDetailView` vurderer regelen på nytt ved bekreftelse. Besøket kan lagres selv om værdata mangler, og bruker varseldata fra mellomlageret hvis de er klare.
- Nearby Walk starter fra en måling på høyst to minutter med høyst 300 meters oppgitt usikkerhet. Derfra velger funksjonen nærmeste neste sted, med høyst 1,5 km per etappe og 3 km totalt i luftlinje. Det gir et forslag som kan regnes ut lokalt når de lagrede stedene endres. Journal leser de eksisterende besøkene og sorterer dem på dato.
- Stedsøket bruker `.task(id:)` med en kort ventetid, slik at forrige søk kan avbrytes når brukeren skriver videre. Journey Planner tilbyr et GraphQL-API (Entur AS, 2026). En oppgavegruppe henter avganger fra flere holdeplasser samtidig, så ventetiden styres av det tregeste oppslaget. `TimelineView` oppdaterer nedtellingen og fjerner passerte avganger lokalt. Avganger og vær mellomlagres for å begrense antall oppslag.
- `MapReader` gir tilgang til kartets proxy (Apple Inc., u.å.-c). Waypoint bruker proxyens `convert`-metode til å gjøre et trykk om til en koordinat. Brukeren kan dermed lagre et sted de peker ut selv. `AnyLayout` og `ViewThatFits` lar kort og knapper få plass ved store tekststørrelser.
- `PhotosPicker` gir appen tilgang til bildet brukeren velger (Apple Inc., u.å.-d). Bildet skaleres ned før lagring, og `@Attribute(.externalStorage)` lar SwiftData lagre bildedata ved siden av hovedlageret (Apple Inc., u.å.-a). For postkort tegner `ImageRenderer` visningen om til et bilde (Apple Inc., u.å.-b). Brukeren kan dele bildet med `ShareLink`.

## Kontroller

Testene i `WaypointFoundation` dekker blant annet innsjekkingsregler, avstandslogikk og fremdrift. `WaypointNetworking` kontrollerer dekoding mot lagrede svar. `WaypointData` tester CRUD, innsjekking, mellomlagring og migrering fra et V1-lager til V3.

En gjennomgang i simulatoren kan følge én oppføring fra Entur-søk til lagring, åpning, innsjekking og postkort. Start appen på nytt for å se at stedet og innsjekkingen fortsatt er der. Bruk en egen oppføring til redigering og sletting.

## Kilder og hjelpemidler

Stedsøk og avgangsdata kommer fra Entur under Norsk lisens for offentlige data (Entur AS, u.å., 2026). Værdata kommer fra MET Norway under Creative Commons Navngivelse 4.0 Internasjonal (Meteorologisk institutt, 2021). Kartgrunnlaget kommer fra Apple Maps.

### Bruk av kunstig intelligens

Jeg kom selv opp med funksjonene som går utover pensum. Jeg brukte Claude (Anthropic, u.å.) og Codex (OpenAI, u.å.) til å undersøke hvordan idéene kunne gjennomføres og forbedres. Jeg brukte også KI til å forstå Swift-kode, pensum og forelesningsnotater, og til å feilsøke problemer med blant annet simulatoren og GitHub.

Under feilsøkingen hjalp Codex med konkrete rettelser i prosjektet, blant annet i håndteringen av bilder ved lagring. Codex kjørte tester og bygde appen for simulator etter jeg gjorde det for å dobbeltsjekke om alt kjører som det skal. Jeg fikk også hjelp med README språk og oppsett, kildekontroll, plan for gjennomgang av videoene.

### Kildeliste

Anthropic. (u.å.). *Claude* [KI-assistent]. https://claude.com/product/overview

Apple Inc. (u.å.-a). *externalStorage*. Apple Developer Documentation. Hentet 22. november 2026 fra https://developer.apple.com/documentation/swiftdata/schema/attribute/option/externalstorage

Apple Inc. (u.å.-b). *ImageRenderer*. Apple Developer Documentation. Hentet 22. november 2026 fra https://developer.apple.com/documentation/swiftui/imagerenderer

Apple Inc. (u.å.-c). *MapReader*. Apple Developer Documentation. Hentet 22. november 2026 fra https://developer.apple.com/documentation/mapkit/mapreader

Apple Inc. (u.å.-d). *PhotosPicker*. Apple Developer Documentation. Hentet 22. november 2026 fra https://developer.apple.com/documentation/photosui/photospicker

Apple Inc. (2023, 21. juni). *Privacy*. Apple Human Interface Guidelines. https://developer.apple.com/design/human-interface-guidelines/privacy

Apple Inc. (2024, 18. desember). *Maps*. Apple Human Interface Guidelines. https://developer.apple.com/design/human-interface-guidelines/maps

Apple Inc. (2025, 9. juni). *Accessibility*. Apple Human Interface Guidelines. https://developer.apple.com/design/human-interface-guidelines/accessibility

Arnesen, J. S. (2026a). *PG5602 1 26H Forelesning - Oslo* [Samling av øvingsoppgaver og kodeeksempler]. Canvas, Kristiania.

Arnesen, J. S. (2026b, 6. november). *Huskeliste* [Vedlegg til kunngjøringen «Eksamensinfo»]. Canvas, Kristiania.

Entur AS. (u.å.). *Geocoder*. Entur Docs. Hentet 22. november 2026 fra https://developer.entur.org/pages-geocoder-intro/

Entur AS. (2026, 3. november). *Journey Planner*. Entur for Developers. https://developer.entur.no/docs/open-services/journey-planner

Meteorologisk institutt. (u.å.). *Locationforecast*. Hentet 22. november 2026 fra https://api.met.no/weatherapi/locationforecast/2.0/documentation

Meteorologisk institutt. (2021, 1. februar). *Licensing and crediting*. https://www.met.no/en/free-meteorological-data/Licensing-and-crediting

Oleksy, T. & Wnuk, A. (2017). Catch them all and increase your place attachment! The role of location-based augmented reality games in changing people - place relations. *Computers in Human Behavior, 76*, 3–8. https://doi.org/10.1016/j.chb.2017.06.008

OpenAI. (u.å.). *Codex* [KI-verktøy for programmering]. https://openai.com/codex/

The Pokémon GO team. (2023, 20. juli). *Celebrate the launch of Routes with the Blaze New Trails event!* Pokémon GO. https://pokemongo.com/news/routes-new-feature-blaze-new-trails
