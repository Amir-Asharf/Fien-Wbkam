// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:flutter/material.dart';

// class CustomNetImage extends StatelessWidget {
//   const CustomNetImage(
//       {super.key,
//       required this.image,
//       this.height,
//       this.width,
//       this.loadingWidget, this.fit, this.errorWidget});
//   final String image;
//   final double? height;
//   final double? width;
//   final Widget? loadingWidget;
//   final Widget? errorWidget;
//   final BoxFit? fit;

//   @override
//   Widget build(BuildContext context) {
//     return CachedNetworkImage(
//       height: height,
//       width: width,
//       imageUrl: image,
//       fit:fit ,
//       placeholder: (context, url) =>
//           loadingWidget ??
//           const Center(
//             child: CircularProgressIndicator(),
//           ),
//       errorWidget: (context, url, error) => errorWidget ?? const Icon(Icons.error),
//     );
//   }
// }
