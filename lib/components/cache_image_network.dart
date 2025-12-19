

import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../constants/images.dart';


class KCustomImageNetwork extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final String? errorImage;
  final BoxFit boxFit;
  final BorderRadius? borderRadius;


  const KCustomImageNetwork({super.key,this.borderRadius, required this.imageUrl, this.width, this.height,this.errorImage = noImagePreview, this.boxFit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
        imageUrl: imageUrl,
        height: height,
        width: width,
        imageBuilder: (context, imageProvider) => Container(
          width: width,
          height: height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius:borderRadius ,
            image: DecorationImage(
                image: imageProvider,
                fit: boxFit
            ),
          ),
          alignment: Alignment.bottomCenter,
        ),
        placeholder: (context, url) => Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: Colors.grey,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        errorWidget: (context, url, error) => Image.asset(errorImage??noImagePreview,width: width,height: height,fit: BoxFit.cover,)
    );
  }
}
