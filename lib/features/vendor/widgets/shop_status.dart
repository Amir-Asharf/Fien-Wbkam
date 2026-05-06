import 'package:flutter/material.dart';

Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'inactive':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
  handleStatusName(String status){
    switch(status){
      case 'Acepted':
        return 'مفعل';
      case 'Pending':
        return 'قيد التحقق';
      case 'inactive':
        return 'غير مفعل';
      default:
        return 'غير مفعل';
    }
  }