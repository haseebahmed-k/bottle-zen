import 'tube.dart';

class GameLevel {
  GameLevel({
    required this.number,
    required this.seed,
    required List<Tube> tubes,
    required this.colorCount,
    required this.capacity,
  }) : tubes = List.unmodifiable(tubes);

  final int number;
  final int seed;
  final List<Tube> tubes;
  final int colorCount;
  final int capacity;

  List<Tube> get initialTubes => tubes;
}
