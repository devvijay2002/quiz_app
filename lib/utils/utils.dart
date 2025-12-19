import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';


class Utils{






  static void showSnack(BuildContext? context, String msg,{int? duration}) {
    if (context == null) {
      return;
    }
    if(duration !=null){
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(msg),
            duration:  Duration(seconds: duration)
        ),
      );
    }else{
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
        ),
      );
    }
  }


  String getRandomString(List<String> list) {
    if (list.isEmpty) return '';

    final random = Random();
    int i = random.nextInt(list.length);
    return list[i];
  }


}