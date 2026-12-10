import 'package:flutter/material.dart';
import 'package:recetas/ui/theme/app_spacing.dart';

/// Helpers de espaciado alineados a [AppSpacing] para evitar `SizedBox` mágicos.
const Widget horizontalSpaceXs = SizedBox(width: AppSpacing.xs4);
const Widget horizontalSpaceS = SizedBox(width: AppSpacing.s8);
const Widget horizontalSpaceM = SizedBox(width: AppSpacing.m12);
const Widget horizontalSpaceL = SizedBox(width: AppSpacing.l16);

const Widget verticalSpaceXs = SizedBox(height: AppSpacing.xs4);
const Widget verticalSpaceS = SizedBox(height: AppSpacing.s8);
const Widget verticalSpaceM = SizedBox(height: AppSpacing.m12);
const Widget verticalSpaceL = SizedBox(height: AppSpacing.l16);
const Widget verticalSpaceXl = SizedBox(height: AppSpacing.xl20);
const Widget verticalSpaceXxl = SizedBox(height: AppSpacing.xxl24);
const Widget verticalSpaceXxxl = SizedBox(height: AppSpacing.xxxl32);

Widget horizontalSpace(double width) => SizedBox(width: width);
Widget verticalSpace(double height) => SizedBox(height: height);

double screenWidth(BuildContext context) => MediaQuery.sizeOf(context).width;
double screenHeight(BuildContext context) => MediaQuery.sizeOf(context).height;
