import 'liquid_layer.dart';

class Tube {
  Tube({
    required this.capacity,
    required List<LiquidLayer> layers,
  }) : layers = List.unmodifiable(layers) {
    if (layers.any((layer) => layer.units <= 0) || units > capacity) {
      throw ArgumentError('Tube layers must fit within its capacity.');
    }
  }

  final int capacity;
  final List<LiquidLayer> layers;

  int get units => layers.fold(0, (total, layer) => total + layer.units);
  int get remainingCapacity => capacity - units;
  bool get isEmpty => layers.isEmpty;
  bool get isFull => units == capacity;
  int? get topColor => isEmpty ? null : layers.last.colorId;
  int get topRun => isEmpty ? 0 : layers.last.units;

  Tube withLayers(List<LiquidLayer> value) =>
      Tube(capacity: capacity, layers: value);

  List<int> get unitColors => [
        for (final layer in layers)
          for (var i = 0; i < layer.units; i++) layer.colorId,
      ];

  @override
  bool operator ==(Object other) =>
      other is Tube &&
      other.capacity == capacity &&
      _listEquals(other.layers, layers);

  @override
  int get hashCode => Object.hash(capacity, Object.hashAll(layers));
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
