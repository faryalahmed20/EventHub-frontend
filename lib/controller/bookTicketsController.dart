import 'package:get/get.dart';

class Bookticketscontroller extends GetxController{
   RxInt count = 0.obs;
  RxInt amount = 0.obs;
  RxInt vipcount = 0.obs;
  RxInt vipamount = 0.obs;

  void increment() {
    count.value++;
    amount.value += 2000;
  }

  void decrement() {
    if (count.value > 0) {
      count.value--;
      amount.value -= 2000;
    }
  }

  void vipincrement() {
    vipcount.value++;
    vipamount.value += 4000;
  }

  void vipdecrement() {
    if (vipcount.value > 0) {
      vipcount.value--;
      vipamount.value -= 4000;
    }
  }
}