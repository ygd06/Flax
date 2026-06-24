import 'package:flax/core/data/data_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

extension Providers on BuildContext {
  DataProvider get dataProvider => Provider.of<DataProvider>(this, listen: false);
}
