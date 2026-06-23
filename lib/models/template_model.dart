import 'package:flutter/material.dart';

class TemplateModel {
  final String id;
  final String name;
  final String author;
  final String profession;
  final Color sidebarColor;
  final String chipText;
  final Color chipColor;
  final Color chipBgColor;
  final bool isLiked;
  final bool hasLeftSidebar;
  final bool hasTopHeader;
  final Color? darkBlockColor;
  final String? imagePath;

  TemplateModel({
    required this.id,
    required this.name,
    required this.author,
    required this.profession,
    required this.sidebarColor,
    required this.chipText,
    required this.chipColor,
    required this.chipBgColor,
    this.isLiked = false,
    this.hasLeftSidebar = false,
    this.hasTopHeader = false,
    this.darkBlockColor,
    this.imagePath,
  });

  TemplateModel copyWith({
    bool? isLiked,
  }) {
    return TemplateModel(
      id: id,
      name: name,
      author: author,
      profession: profession,
      sidebarColor: sidebarColor,
      chipText: chipText,
      chipColor: chipColor,
      chipBgColor: chipBgColor,
      isLiked: isLiked ?? this.isLiked,
      hasLeftSidebar: hasLeftSidebar,
      hasTopHeader: hasTopHeader,
      darkBlockColor: darkBlockColor,
      imagePath: imagePath,
    );
  }
}
