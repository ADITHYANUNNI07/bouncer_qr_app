// ignore_for_file: depend_on_referenced_packages

import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:bouncer_qr_app/res/enums.dart';
import 'package:bouncer_qr_app/res/theme/colors.dart';
import 'package:bouncer_qr_app/res/theme/dimens.dart';
import 'package:bouncer_qr_app/utilities/app_extensions.dart';
import 'package:bouncer_qr_app/utilities/asset_constants.dart';

class AppImage extends StatelessWidget {
  const AppImage.asset(
    this.path, {
    super.key,
    this.name = 'U',
    this.fit,
    this.isProfileImage = false,
    this.dimensions,
    this.height,
    this.width,
    this.radius,
    this.borderRadius,
    this.border,
    this.padding,
    this.color,
  }) : _imageType = ImageType.asset,
       showError = false;

  const AppImage.svg(
    this.path, {
    super.key,
    this.name = 'U',
    this.fit,
    this.isProfileImage = false,
    this.dimensions,
    this.height,
    this.width,
    this.radius,
    this.color,
    this.borderRadius,
    this.border,
    this.padding,
  }) : _imageType = ImageType.svg,
       showError = false;

  const AppImage.network(
    this.path, {
    super.key,
    this.name = 'U',
    this.fit,
    this.isProfileImage = false,
    this.dimensions,
    this.height,
    this.width,
    this.radius,
    this.borderRadius,
    this.border,
    this.showError = true,
    this.padding,
  }) : _imageType = ImageType.network,
       color = null;

  const AppImage.file(
    this.path, {
    super.key,
    this.name = 'U',
    this.fit,
    this.isProfileImage = true,
    this.dimensions,
    this.height,
    this.width,
    this.radius,
    this.borderRadius,
    this.border,
    this.padding,
  }) : _imageType = ImageType.file,
       showError = false,
       color = null;

  final String path;
  final String name;
  final bool isProfileImage;
  final double? dimensions;
  final double? height;
  final double? width;
  final double? radius;
  final Color? color;
  final BorderRadius? borderRadius;
  final ImageType _imageType;
  final Border? border;
  final bool showError;
  final EdgeInsets? padding;
  final BoxFit? fit;

  @override
  Widget build(BuildContext context) => Container(
    height: height ?? dimensions,
    width: width ?? dimensions,
    padding: padding,
    decoration: BoxDecoration(
      borderRadius: isProfileImage
          ? null
          : borderRadius ?? BorderRadius.circular(radius ?? 0),
      shape: isProfileImage ? BoxShape.circle : BoxShape.rectangle,
      border: border,
    ),
    clipBehavior: Clip.antiAlias,
    child: switch (_imageType) {
      ImageType.asset => _Asset(
        path,
        fit: fit,
        dimensions: dimensions,
        height: height,
        width: width,
      ),
      ImageType.svg => _Svg(
        path,
        fit: fit,
        color: color,
        dimensions: dimensions,
        height: height,
        width: width,
      ),
      ImageType.file => _File(
        path,
        fit: fit,
        dimensions: dimensions,
        height: height,
        width: width,
      ),
      ImageType.network => _Network(
        path,
        fit: fit,
        isProfileImage: isProfileImage,
        name: name,
        showError: showError,
        dimensions: dimensions,
        height: height,
        width: width,
      ),
    },
  );
}

class _Asset extends StatelessWidget {
  const _Asset(this.path, {this.fit, this.dimensions, this.height, this.width});

  final String path;
  final BoxFit? fit;
  final double? dimensions;
  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) => Image.asset(
    path,
    fit: fit,
    height: dimensions ?? height,
    width: dimensions ?? width,
  );
}

class _File extends StatelessWidget {
  const _File(this.path, {this.fit, this.dimensions, this.height, this.width});

  final String path;
  final BoxFit? fit;
  final double? dimensions;
  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) => Image.file(
    File(path),
    fit: fit ?? BoxFit.cover,
    height: dimensions ?? height,
    width: dimensions ?? width,
  );
}

class _Network extends StatelessWidget {
  const _Network(
    this.imageUrl, {
    required this.name,
    required this.isProfileImage,
    required this.showError,
    this.fit,
    this.dimensions,
    this.height,
    this.width,
  });

  final String imageUrl;
  final String name;
  final bool isProfileImage;
  final bool showError;
  final BoxFit? fit;
  final double? dimensions;
  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.trim().isEmpty) {
      return _ErrorImage(
        isProfileImage: isProfileImage,
        name: name,
        showError: showError,
      );
    }
    return CachedNetworkImage(
      key: Key('$imageUrl'),
      fadeOutDuration: const Duration(milliseconds: 0),
      imageUrl: imageUrl,
      fit: fit ?? BoxFit.cover,
      alignment: Alignment.center,
      height: dimensions ?? height,
      width: dimensions ?? width,
      cacheManager: CacheManager(
        Config(
          'customCacheKey',
          stalePeriod: const Duration(days: 2),
          maxNrOfCacheObjects: 100,
        ),
      ),
      imageBuilder: (_, image) {
        try {
          if (imageUrl.trim().isEmpty) {
            return _ErrorImage(
              isProfileImage: isProfileImage,
              name: name,
              showError: showError,
            );
          }
          return Container(
            decoration: BoxDecoration(
              shape: isProfileImage ? BoxShape.circle : BoxShape.rectangle,
              image: DecorationImage(image: image, fit: fit ?? BoxFit.cover),
            ),
          );
        } catch (e) {
          return _ErrorImage(
            isProfileImage: isProfileImage,
            name: name,
            showError: showError,
          );
        }
      },
      placeholder: (context, url) {
        var showNameText = '';
        if (name.isNotEmpty) {
          if (name.trim().length > 2) {
            final splitName = name.split('');
            showNameText += splitName.first + splitName[1];
          }
        }
        return isProfileImage
            ? Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  shape: isProfileImage ? BoxShape.circle : BoxShape.rectangle,
                ),
                child: isProfileImage && name.trim().isNotEmpty
                    ? showNameText.isNotEmpty
                          ? Text(
                              showNameText.toUpperCase(),
                              style: context.textTheme.titleSmall?.copyWith(
                                color: AppColors.whiteColor,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : const AppImage.svg(
                              AssetConstants.apple,
                              color: AppColors.whiteColor,
                            )
                    : const SizedBox.shrink(),
              )
            : const Center(child: AppImage.svg(AssetConstants.apple));
      },
      errorWidget: (context, url, error) => _ErrorImage(
        isProfileImage: isProfileImage,
        name: name,
        showError: showError,
      ),
    );
  }
}

class _Svg extends StatelessWidget {
  const _Svg(
    this.path, {
    this.color,
    this.fit,
    this.dimensions,
    this.height,
    this.width,
  });

  final String path;
  final Color? color;
  final BoxFit? fit;
  final double? dimensions;
  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final fit0 = fit ?? BoxFit.contain;
    final filter0 = color != null
        ? ColorFilter.mode(color!, BlendMode.srcIn)
        : null;
    final height0 = dimensions ?? height;
    final width0 = dimensions ?? width;
    if (path.isValidUrl) {
      return SvgPicture.network(
        path,
        fit: fit0,
        colorFilter: filter0,
        height: height0,
        width: width0,
      );
    }
    return SvgPicture.asset(
      path,
      fit: fit0,
      colorFilter: filter0,
      height: height0,
      width: width0,
    );
  }
}

class _ErrorImage extends StatelessWidget {
  const _ErrorImage({
    required this.isProfileImage,
    required this.name,
    required this.showError,
  });

  final bool isProfileImage;
  final String name;
  final bool showError;

  @override
  Widget build(BuildContext context) {
    var showNameText = '';
    if (name.isNotEmpty) {
      if (name.trim().length > 2) {
        final splitName = name.split('');
        showNameText += splitName.first + splitName[1];
      }
    }
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isProfileImage ? AppColors.primaryColor : AppColors.colorEEEEEE,
        shape: isProfileImage ? BoxShape.circle : BoxShape.rectangle,
      ),
      child: !showError || isProfileImage
          ? showNameText.trim().isEmpty
                ? const AppImage.svg(
                    AssetConstants.apple,
                    color: AppColors.whiteColor,
                  )
                : Text(
                    showNameText.trim().isEmpty
                        ? ''
                        : showNameText.toUpperCase(),
                    style: !isProfileImage
                        ? context.textTheme.displayMedium?.copyWith(
                            color: AppColors.blackColor,
                            fontWeight: FontWeight.bold,
                          )
                        : context.textTheme.titleSmall?.copyWith(
                            color: AppColors.whiteColor,
                            fontWeight: FontWeight.bold,
                          ),
                  )
          : Container(
              decoration: BoxDecoration(
                color: AppColors.colorEEEEEE,
                borderRadius: BorderRadius.circular(Dimens.eight),
              ),
              alignment: Alignment.center,
              child: SvgPicture.asset(AssetConstants.apple),
            ),
    );
  }
}
