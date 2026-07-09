import 'package:uuid/uuid.dart';

class MyClass {
  void test() {
    print(const Uuid().v4());
  }
}

void main() {
  final obj = MyClass();
  for (int i = 0; i < 5; i++) {
    obj.test();
  }
}
