class RollingBuffer<T> {
  RollingBuffer(this.maxLength);

  final int maxLength;
  final List<T> _items = <T>[];

  List<T> get items => List<T>.unmodifiable(_items);

  void add(T value) {
    _items.add(value);
    if (_items.length > maxLength) {
      _items.removeAt(0);
    }
  }
}
