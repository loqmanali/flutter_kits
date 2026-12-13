import 'package:woocommerce_kit/src/core/json_read.dart';

extension AdminJsonRead on JsonMap {
  List<int> ints(String key) => [
    for (final item in JsonRead(this).values(key))
      item is int
          ? item
          : (throw FormatException('an item of "$key" is not an integer')),
  ];
}
