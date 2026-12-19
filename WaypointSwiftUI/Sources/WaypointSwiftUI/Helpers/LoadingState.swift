/// Hva en visning viser mens den laster noe fra nettet.
///
/// *Visningen* eier lastetilstanden sin, fordi «laster denne skjermen?» er et UI-spørsmål.
/// Repositoryet eier bare selve dataene.
enum LoadingState<Value> {
    case idle
    case loading
    case loaded(Value)
    case failed(message: String)
}
