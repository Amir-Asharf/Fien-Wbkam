

import 'package:shebin_shop/constants/cache_helper.dart';

bool checkIsLogin() {
  var token = CacheHelper().getData(key: "TOKEN");
  if (token == null) {
    return false;
  } else {
    return true;
  }
}